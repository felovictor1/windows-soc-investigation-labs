# SOC Incident Report â€” CASE-001

## 1. Case Metadata
* **Case ID:** CASE-001
* **Title:** Encoded PowerShell Execution (Benign Lab Simulation)
* **Host:** `WIN11-LAB-01`
* **User:** `WIN11-LAB-01\LabUser`
* **Date / Time (UTC):** 2026-12-29 13:28:35.727 UTC
* **Date / Time (Local EET):** 2026-12-29 15:28:35
* **Severity:** Low (Benign / Authorized Test)
* **Disposition:** Closed â€” False Positive / Authorized Simulation
* **Primary Data Source:** `Microsoft-Windows-Sysmon/Operational` (Event ID 1)

## 2. Executive Summary
On December 29, 2026 at 13:28:35 UTC, an elevated PowerShell process (`PID 2476`) spawned a child PowerShell process (`PID 7444`) executing an obfuscated command using `-NoProfile -EncodedCommand`. Decoding the UTF-16LE Base64 payload revealed a benign test command (`Write-Output "SOC-LAB benign test"`). No malicious actions, persistence mechanisms, or unauthorized modifications were observed.

## 3. Event Details & Process Artifacts
| Field | Value |
| :--- | :--- |
| **Event ID** | Sysmon Event ID 1 (Process Create) |
| **Image** | `C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe` |
| **OriginalFileName** | `PowerShell.EXE` |
| **FileVersion** | `10.0.26100.10068 (WinBuild.160101.0800)` |
| **ProcessId / Guid** | `7444` / `{a0cab7ca-b583-6b33-9d05-000000002100}` |
| **ParentImage** | `C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe` |
| **ParentProcessId / Guid** | `2476` / `{a0cab7ca-acfb-6b33-8404-000000002100}` |
| **CurrentDirectory** | `C:\SOC-Lab\` |
| **LogonId / Session** | `0x341ED` / Terminal Session `1` |
| **IntegrityLevel** | `High` (Elevated) |
| **CommandLine** | `"C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -EncodedCommand VwByAGkAdABlAC0ATwB1AHQAcAB1AHQAIAAiAFMATwBDAC0ATABBAEIAIABiAGUAbgBpAGcAbgAgAHQAZQBzAHQAIgA=` |
| **Decoded Payload** | `Write-Output "SOC-LAB benign test"` |
| **SHA256** | `95CE2ACBC6CD9D7F4A22759D39A8D40FC2A53CEEECF068EF856849F0D2076961` |
| **MD5** | `BA0CEF241823EF6E909AC4FA9C7C9C65` |
| **IMPHASH** | `D13BDC01ABFF6F56AD7B49B3F47C0DE2` |

## 4. MITRE ATT&CK Mapping
* **T1059.001** â€” Command and Scripting Interpreter: PowerShell
* **T1027** â€” Obfuscated Files or Information (Base64-encoded command line)

## 5. Timeline
* **13:28:35.727 UTC** â€” `powershell.exe` (`PID 2476`) spawned `powershell.exe` (`PID 7444`) with `-NoProfile -EncodedCommand` from `C:\SOC-Lab\` under `WIN11-LAB-01\LabUser` (High Integrity).
* **13:28:38 UTC** â€” Evidence logs exported to `C:\SOC-Lab\Cases\CASE-001\Evidence\Original\Sysmon.evtx` and `PowerShell.evtx`.

## 6. Analysis & Telemetry Gap
* **Process Lineage:** Parent-to-child `powershell.exe` -> `powershell.exe` with `-NoProfile -EncodedCommand` is a high-signal pattern commonly used in living-off-the-land attacks, warranting triage even though this instance was benign.
* **Payload Verification:** Base64 decoding confirmed the payload only prints `"SOC-LAB benign test"` to stdout.
* **Hash Verification:** Hash matches the native Windows PowerShell 5.1 binary.
* **Telemetry Gap Identified:** `Microsoft-Windows-PowerShell/Operational` Event ID `4104` (Script Block Logging) did not record the script block content, indicating Script Block Logging is currently disabled or not capturing this event.

## 7. Recommendations
1. **Enable PowerShell Script Block Logging (Event ID 4104)** so analysts can inspect deobfuscated script content even when commands are invoked dynamically in memory or via nested wrappers.
2. **Maintain Sysmon Event ID 1** visibility on `-EncodedCommand`, `-enc`, and `-NoProfile` flags for process-creation alerting.
3. **Preserve Original Evidence:** Keep exported `.evtx` files read-only inside `Evidence\Original\` and generate SHA256 hashes for chain-of-custody documentation.
