# SOC Incident Report â€” CASE-002

## 1. Case Metadata
* **Case ID:** CASE-002
* **Title:** Windows Failed Logon / Brute-Force Triage (Controlled Lab Simulation)
* **Host:** `WIN11-LAB-01`
* **Target Account:** `WIN11-LAB-01\SOC-Lab-Test` (Standard Local User)
* **Initiating Account:** `WIN11-LAB-01\LabUser`
* **Investigation Window (UTC):** 2026-12-29 13:36:39.827 UTC â€“ 13:36:43.880 UTC
* **Investigation Window (Local EET):** 2026-12-29 15:36:39 â€“ 15:36:43
* **Severity:** Low (Benign / Authorized Test)
* **Disposition:** Closed â€” False Positive / Authorized Simulation
* **Primary Data Source:** Windows Security Event Log (`Event ID 4625`)

## 2. Executive Summary
On December 29, 2026, three consecutive failed interactive logon attempts (`Event ID 4625`) occurred within 4.05 seconds against the dedicated local test account `WIN11-LAB-01\SOC-Lab-Test`. All three attempts originated locally from `WIN11-LAB-01` (`::1`) via the Secondary Logon service (`seclogo`) under `WIN11-LAB-01\LabUser`. The failure sub-status (`0xc000006a`) confirms incorrect password submissions against a valid account. No subsequent successful logon (`Event ID 4624`) or external source IP activity was observed.

## 3. Event Timeline
| # | UTC Time | Local Time (EET) | Event ID | Target Account | Logon Type | Status / SubStatus | Source IP | Logon Process |
| :- | :--- | :--- | :- | :--- | :- | :--- | :--- | :--- |
| 1 | `13:36:39.827` | `15:36:39.827` | `4625` | `SOC-Lab-Test` | `2` (Interactive) | `0xc000006d` / `0xc000006a` | `::1` | `seclogo` |
| 2 | `13:36:41.862` | `15:36:41.862` | `4625` | `SOC-Lab-Test` | `2` (Interactive) | `0xc000006d` / `0xc000006a` | `::1` | `seclogo` |
| 3 | `13:36:43.880` | `15:36:43.880` | `4625` | `SOC-Lab-Test` | `2` (Interactive) | `0xc000006d` / `0xc000006a` | `::1` | `seclogo` |

## 4. Technical Analysis
* **Failure Codes:**
  * `Status: 0xc000006d` â€” Bad username or authentication information.
  * `SubStatus: 0xc000006a` â€” Valid account name, incorrect password (`%%2313`).
* **Source & Process Context:**
  * `WorkstationName: WIN11-LAB-01`, `IpAddress: ::1`, `IpPort: 0` confirm local loopback execution rather than remote network/RDP authentication.
  * `LogonProcessName: seclogo` and `ProcessName: C:\Windows\System32\svchost.exe` indicate credential validation initiated via Secondary Logon (`Start-Process -Credential` / `runas`) by `WIN11-LAB-01\LabUser`.
* **Brute-Force Determination:** **Negative.** Three isolated local failures from the same interactive user context over 4 seconds do not constitute a brute-force attack.

## 5. MITRE ATT&CK Mapping
* **T1110.001** â€” Brute Force: Password Guessing *(simulated pattern only; benign test)*

## 6. Evidence & Recommendations
* **Evidence Preserved:** `C:\SOC-Lab\Cases\CASE-002\Evidence\Original\Security.evtx`
* **Parsed Export:** `C:\SOC-Lab\Cases\CASE-002\Exports\CASE-002-4625-Parsed.txt`
* **Recommendations:**
  1. Remove the temporary `SOC-Lab-Test` local account once lab documentation is finalized.
  2. In production, alert on high-frequency `4625` bursts (e.g., â‰¥ 10 failures in 60 seconds) especially for `LogonType 3` (Network) or `LogonType 10` (RDP) from non-loopback IPs, or any `4625` spike immediately followed by a `4624` success.
  3. Preserve `Security.evtx` with SHA256 hashes for chain-of-custody records.
