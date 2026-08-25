# Microsoft Defender for Office 365 - Detections and Insights Dashboard

A Splunk Dashboard Studio dashboard that visualizes Microsoft Defender for Office 365 (MDO) email-security posture and detections, built on Microsoft Defender XDR Advanced Hunting data. It brings the same detection insights and visuals as the Microsoft Sentinel workbook of the same name to teams who run Splunk.

Thirteen tabs cover the executive summary, email malware, phishing, impersonation and BEC, spam, file malware in collaboration storage, URLs and clicks, top users and exfiltration, detection overrides, post-delivery and quarantine, false-negative and false-positive submissions, and a Security Operations Center view.

## Requirements

- A recent Splunk Enterprise or Splunk Cloud Platform release with Dashboard Studio (the dashboard uses Dashboard Studio version 2).
- Microsoft Defender XDR Advanced Hunting data streamed into Splunk via Event Hubs (the email tables). The app ships the dashboard only; you set up ingestion.
- Advanced Hunting tables used: EmailEvents, EmailPostDeliveryEvents, EmailUrlInfo, UrlClickEvents, CloudAppEvents, AlertEvidence. Defender incidents (optional) via the Graph-based incident feed.

## Set up

Two macros tell the dashboard where your data lives. Edit them under Settings > Advanced search > Search macros (in this app), or in `default/macros.conf`:

- `mdo_index` - the index holding the MDO Advanced Hunting stream (default `index=mdo_stream`).
- `mdo_incident_index` - the index holding Defender incidents (default `index=mdo_incidents`).

Open the app, select the dashboard from the navigation, and set the time picker to a range your data covers (for example, Last 30 days).

## Notes

Ingestion setup (the Microsoft Defender XDR streaming API to Event Hubs to Splunk) is documented by Microsoft and Splunk. See the project on GitHub for links and a fuller walkthrough: https://github.com/damozes1/mdo-detections-and-insights-splunk

An independent community project, not endorsed by or affiliated with Microsoft or Splunk. Provided as-is under the MIT license; product names and trademarks belong to their respective owners.
