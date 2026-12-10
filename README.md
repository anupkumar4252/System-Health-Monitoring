# Linux System Health Monitoring Script

## Project Overview
A Bash-based Linux system monitoring tool that checks system health and generates alerts when resource usage exceeds predefined thresholds.

## Technologies Used
- Linux Ubuntu
- Bash Scripting
- AWS EC2
- MobaXterm
- Git and GitHub

## Features
- CPU usage monitoring
- Memory usage monitoring
- Disk space monitoring
- Running process monitoring
- Automatic threshold-based alerts
- Alert logging
- Continuous monitoring

## Default Thresholds

| Metric | Threshold |
|---|---|
| CPU | 80% |
| Memory | 80% |
| Disk | 80% |
| Processes | 300 |

## Execution

```bash
chmod +x system_health.sh
./system_health.sh
```

## Continuous Monitoring

```bash
./system_health.sh --interval 10
```

## Custom Threshold Example

```bash
CPU_THRESHOLD=50 ./system_health.sh
MEMORY_THRESHOLD=70 ./system_health.sh
```

## Alert Testing

The project was tested using:
- CPU stress testing with stress-ng
- Custom memory thresholds
- Custom disk thresholds
- Custom process thresholds

## Log File

All monitoring results and alerts are stored in:

```text
logs/health.log
```

## Outcome

Successfully developed and tested a Linux system health monitoring solution using Bash scripting on AWS EC2.
# System-Health-Monitoring
