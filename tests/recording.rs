// Copyright 2026 Au-Zone Technologies Inc.
// SPDX-License-Identifier: Apache-2.0

//! Runs the recorder against a publisher on the loopback interface and reads
//! the file it writes.

use mcap::{
    read::ChunkFlattener,
    records::{Metadata, Record},
    MessageStream, Summary,
};
use std::{
    collections::BTreeSet,
    fs,
    net::TcpListener,
    path::PathBuf,
    process::{Command, Output},
    sync::{
        atomic::{AtomicBool, Ordering},
        Arc,
    },
    thread::JoinHandle,
    time::Duration,
};
use zenoh::{Config, Session, Wait};

const TOPIC: &str = "camera/status";

/// Environment variables that change what the recorder does or logs.
const RECORDER_ENV: [&str; 10] = [
    "DURATION",
    "COMPRESSION",
    "TOPICS",
    "CUBE_FPS",
    "MODE",
    "CONNECT",
    "LISTEN",
    "STRIP_HOSTNAME",
    "NO_MULTICAST_SCOUTING",
    "RUST_LOG",
];

fn hostname() -> String {
    hostname::get().unwrap().into_string().unwrap()
}

/// Opens a session in the hostname's namespace that listens on a free
/// loopback port. Returns it with its endpoint, or `None` when the port was
/// taken before the session could listen on it.
fn listen_on_loopback() -> Option<(Session, String)> {
    let port = TcpListener::bind("127.0.0.1:0")
        .and_then(|l| l.local_addr())
        .unwrap()
        .port();
    let endpoint = format!("tcp/127.0.0.1:{port}");
    let mut config = Config::default();
    for (key, value) in [
        ("namespace", format!("{:?}", hostname())),
        ("listen/endpoints", format!("[{endpoint:?}]")),
        ("listen/exit_on_failure", "true".to_string()),
        ("scouting/multicast/enabled", "false".to_string()),
    ] {
        config.insert_json5(key, &value).unwrap();
    }
    let session = zenoh::open(config).wait().ok()?;
    Some((session, endpoint))
}

/// Publishes JSON on [`TOPIC`] in the hostname's namespace until dropped.
struct Publisher {
    endpoint: String,
    stop: Arc<AtomicBool>,
    thread: Option<JoinHandle<()>>,
}

impl Publisher {
    fn start() -> Self {
        let (session, endpoint) = (0..5)
            .find_map(|_| listen_on_loopback())
            .expect("a session listening on a loopback port");
        let stop = Arc::new(AtomicBool::new(false));
        let stopped = Arc::clone(&stop);
        let thread = std::thread::spawn(move || {
            while !stopped.load(Ordering::Relaxed) {
                session
                    .put(TOPIC, r#"{"ok":true}"#)
                    .encoding("application/json")
                    .wait()
                    .unwrap();
                std::thread::sleep(Duration::from_millis(20));
            }
        });
        Self {
            endpoint,
            stop,
            thread: Some(thread),
        }
    }
}

impl Drop for Publisher {
    fn drop(&mut self) {
        self.stop.store(true, Ordering::Relaxed);
        if let Some(thread) = self.thread.take() {
            let _ = thread.join();
        }
    }
}

/// Records [`TOPIC`] for one second into an empty directory called `name`.
/// Returns the file's contents and the recorder's output.
fn record(name: &str, args: &[&str], env: &[(&str, &str)]) -> (Vec<u8>, Output) {
    let publisher = Publisher::start();
    let dir = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join(name);
    let _ = fs::remove_dir_all(&dir);
    let mut command = Command::new(env!("CARGO_BIN_EXE_edgefirst-recorder"));
    for name in RECORDER_ENV {
        command.env_remove(name);
    }
    let output = command
        .env("STORAGE", &dir)
        .envs(env.iter().copied())
        .args(["--connect", &publisher.endpoint])
        .args(["--listen", "tcp/127.0.0.1:0"])
        .args(["--no-multicast-scouting", "true"])
        .args(["--duration", "1"])
        .args(args)
        .arg(TOPIC)
        .output()
        .unwrap();
    assert!(output.status.success(), "{output:?}");

    let files: Vec<_> = fs::read_dir(&dir)
        .unwrap()
        .map(|f| f.unwrap().path())
        .collect();
    assert_eq!(files.len(), 1, "{files:?}");
    (fs::read(&files[0]).unwrap(), output)
}

fn metadata(file: &[u8]) -> Vec<Metadata> {
    let summary = Summary::read(file).unwrap().expect("summary");
    summary
        .metadata_indexes
        .iter()
        .map(|i| mcap::read::metadata(file, i).unwrap())
        .collect()
}

/// Names of the Metadata records that come before the first message.
fn metadata_before_messages(file: &[u8]) -> Vec<String> {
    ChunkFlattener::new(file)
        .unwrap()
        .map(Result::unwrap)
        .take_while(|r| !matches!(r, Record::Message { .. }))
        .filter_map(|r| match r {
            Record::Metadata(m) => Some(m.name),
            _ => None,
        })
        .collect()
}

fn topics(file: &[u8]) -> BTreeSet<String> {
    MessageStream::new(file)
        .unwrap()
        .map(|m| m.unwrap().channel.topic.clone())
        .collect()
}

#[test]
fn a_recording_names_its_host_once() {
    let (file, _) = record("names_its_host", &[], &[]);
    let records = metadata(&file);
    let names: Vec<_> = records.iter().map(|m| m.name.as_str()).collect();
    assert_eq!(names, ["clock_sync", "recording_host"]);
    let host = &records[1].metadata;
    assert_eq!(host.len(), 2);
    assert_eq!(host["hostname"], hostname());
    assert_eq!(host["topic_prefix"], "");
    assert_eq!(topics(&file), BTreeSet::from([format!("/{TOPIC}")]));
}

#[test]
fn the_host_record_comes_before_the_first_message() {
    let (file, _) = record("host_before_messages", &[], &[]);
    assert!(!topics(&file).is_empty());
    assert_eq!(
        metadata_before_messages(&file),
        ["clock_sync", "recording_host"]
    );
}

const STRIP_WARNING: &str = "topics are already stored without the hostname";

fn strip_warnings(output: &Output) -> usize {
    String::from_utf8_lossy(&output.stderr)
        .matches(STRIP_WARNING)
        .count()
}

#[test]
fn strip_hostname_stores_topics_whole_and_warns_once() {
    let (file, output) = record("strip_option", &["--strip-hostname"], &[]);
    assert_eq!(topics(&file), BTreeSet::from([format!("/{TOPIC}")]));
    assert_eq!(strip_warnings(&output), 1, "{output:?}");
}

#[test]
fn strip_hostname_in_the_environment_stores_topics_whole_and_warns_once() {
    let (file, output) = record("strip_env", &[], &[("STRIP_HOSTNAME", "true")]);
    assert_eq!(topics(&file), BTreeSet::from([format!("/{TOPIC}")]));
    assert_eq!(strip_warnings(&output), 1, "{output:?}");
}

#[test]
fn strip_hostname_set_to_false_does_not_warn() {
    let (file, output) = record("strip_false", &[], &[("STRIP_HOSTNAME", "false")]);
    assert_eq!(topics(&file), BTreeSet::from([format!("/{TOPIC}")]));
    assert_eq!(strip_warnings(&output), 0, "{output:?}");
}
