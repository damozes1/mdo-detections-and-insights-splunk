# Microsoft Defender for Office 365 - Detections and Insights (Splunk)

*A community example dashboard for Splunk.*

![Overview of the Microsoft Defender for Office 365 Detections and Insights dashboard for Splunk](images/overview-mdo-insights-for-splunk.png)

> **Disclaimer.** This dashboard is developed by a Microsoft Product Manager, however it is not an official Microsoft or Splunk product, and is not endorsed or supported by either. It is an independent community example. "Microsoft Defender for Office 365" and "Splunk" are trademarks of their respective owners, used here only to describe what the dashboard works with. Provided as-is under the MIT license. For official, in-product email security reporting, use the reporting built into Microsoft Defender for Office 365.

## What this is

A Splunk Dashboard Studio dashboard that visualizes Microsoft Defender for Office 365 (MDO) email-security posture and detections, built on Microsoft Defender XDR Advanced Hunting data. It brings the same detection insights and visuals as the [Microsoft Sentinel workbook](https://github.com/Azure/Azure-Sentinel/blob/master/Solutions/Microsoft%20Defender%20XDR/Workbooks/MicrosoftDefenderForOffice365detectionsandinsights.json) of the same name to teams who run Splunk.

It is aimed at security teams who use Microsoft Defender for Office 365 and already stream its raw Advanced Hunting data into Splunk. Treat it as a starting point: import it, point it at your data, and adapt it to your environment.

## About this project

This dashboard is a community companion to the Microsoft Defender for Office 365 reporting work described in the MDO blog series on building custom email-security reports with Power BI and Microsoft Sentinel workbooks:

- [Part 3 - Build custom email security reports with Power BI and workbooks in Microsoft Defender for Office 365](https://techcommunity.microsoft.com/blog/microsoftdefenderforoffice365blog/part-3-build-custom-email-security-reports-with-power-bi-and-workbooks-in-micros/4490127)

It adopts the same metric logic and visual language for Splunk users.

## What's inside

The dashboard has thirteen tabs, aligned to the Sentinel workbook:

| Tab | What it shows |
|---|---|
| **Executive Summary** | Leadership view: protection effectiveness, quarantine-release rate, most-attacked users, and the detection trend. |
| **Email - Malware** | Malware detections by trend, detection technology, delivery location, sender geography, and top targets. |
| **Email - Phish** | Phishing detections by trend, detection technology (including LLM content analysis), classification, and top targets. |
| **Email - Impersonation & BEC** | User, domain and brand impersonation and spoofing, sender authentication (DMARC/DKIM/SPF), and first-contact senders. |
| **Email - Spam** | Spam volume and filter effectiveness, bulk complaint levels, and top spam senders and recipients. |
| **File - Malware (SharePoint, Teams and OneDrive)** | Malicious files in collaboration storage by family, detection source, location, and owner. |
| **URL & Clicks** | Malicious URLs and user click-through outcomes, top malicious URLs, and clicks by workload. |
| **Top Users & Exfiltration** | Most-attacked users, top senders and sender domains, and automatic external email forwarding. |
| **Email - Detection Overrides** | Admin and user allow/block overrides that may impact the action taken on a detected message, plus SecOps mailbox activity. |
| **Post-Delivery & Quarantine** | Zero-hour auto purge (ZAP) actions, post-delivery remediation, and quarantine release by detection technology. |
| **FN Submissions** | Missed threats (false negatives): admin and user submissions, submission accuracy, and top reported senders. |
| **FP Submissions** | False positives: admin and user "not junk" submissions, verdicts, and top affected users. |
| **Security Operations Center (SOC) Insights** | Incident response metrics, investigation and response (AIR), and top malicious email campaigns. |

## Screenshots

A few representative tabs (shown in Splunk Enterprise):

**Email - Malware**

![Microsoft Defender for Office 365 Malware tab in Splunk](images/malware.png)

**Email - Impersonation & BEC**

![Microsoft Defender for Office 365 Impersonation and BEC tab in Splunk](images/impersonation-bec.png)

**File - Malware (SharePoint, Teams and OneDrive)**

![Microsoft Defender for Office 365 File-Malware tab in Splunk](images/file-malware.png)

**URL & Clicks**

![Microsoft Defender for Office 365 URL and Clicks tab in Splunk](images/url-clicks.png)

**Security Operations Center (SOC) Insights**

![Microsoft Defender for Office 365 SOC Insights tab in Splunk](images/soc-insights.png)

## Prerequisites

This repository contains the **dashboard only**. It expects your Microsoft Defender for Office 365 Advanced Hunting data to already be flowing into Splunk. You need:

- **Microsoft Defender for Office 365 Plan 2 (P2).** Advanced Hunting, the data source, is a Plan 2 capability.
- **Advanced Hunting streamed into a Splunk index**, via one of the Microsoft add-ons:
  - **Splunk Add-on for Microsoft Cloud Services** (app [3110](https://splunkbase.splunk.com/app/3110)) - streams Advanced Hunting on port 443 (works on Splunk Cloud), or
  - **Splunk Add-on for Microsoft Security** (app [6207](https://splunkbase.splunk.com/app/6207)) - its "Microsoft Defender Event Hub" input streams Advanced Hunting over native AMQP (self-hosted Splunk Enterprise).
- **(Optional) Defender incidents in a Splunk index** for the SOC Insights tab, via the Splunk Add-on for Microsoft Security (app 6207) in Graph API mode. Without it, that one tab stays empty.
- **Splunk Dashboard Studio** (Splunk Cloud, or Splunk Enterprise 9.x or later).

The dashboard expects the standard Advanced Hunting shape that both add-ons produce: events tagged `category="AdvancedHunting-<Table>"` with the row payload under `properties.*`.

Setting up the streaming pipeline (Event Hub, Entra app, Defender streaming, the add-on inputs) is out of scope for this repository. See Microsoft's and Splunk's own documentation:

- [Defender XDR Streaming API](https://learn.microsoft.com/defender-xdr/streaming-api)
- [Configure streaming to an Event Hub](https://learn.microsoft.com/defender-xdr/streaming-api-event-hub)
- [Splunk Add-on for Microsoft Cloud Services](https://splunkbase.splunk.com/app/3110) and [Splunk Add-on for Microsoft Security](https://splunkbase.splunk.com/app/6207)

## Advanced Hunting tables used

The dashboard reads the following Microsoft Defender XDR Advanced Hunting tables from your stream index. **If a table is not streamed into your index, the visuals that depend on it simply show no data - this is not an error, and the rest of the dashboard is unaffected.** A common case is `CloudAppEvents`, which is high-volume and is sometimes not streamed (or is filtered) to control ingest cost.

| Table | Powers | If not streamed |
|---|---|---|
| `EmailEvents` | Core email detections and KPIs across most tabs (Executive Summary, Malware, Phish, Impersonation & BEC, Spam, Top Users, Overrides) | Most of the dashboard shows no data |
| `EmailPostDeliveryEvents` | ZAP actions and the Post-Delivery & Quarantine tab; part of Executive effectiveness | Post-delivery, ZAP and quarantine visuals are empty |
| `EmailUrlInfo` | URL analysis on the URL & Clicks tab | URL visuals are empty |
| `UrlClickEvents` | URL click-through on the URL & Clicks tab | Click visuals are empty |
| `CloudAppEvents` | Admin and user submissions (FN & FP Submissions tabs), the interim File-Malware tab, and admin-submission parts of Spam and Executive effectiveness | Those tabs and visuals are empty (see the high-volume note above) |
| `AlertEvidence` | Automated investigation and response parts of the SOC Insights tab | Those SOC visuals are empty |

The SOC Insights tab's incident metrics come from the Defender incidents pipeline (`mdo_incident_index`), not an Advanced Hunting table.

## Set up the dashboard

Two steps: define two macros, then import the dashboard.

### 1. Define the two macros

The dashboard never hard-codes an index; it reads through two search macros so it is portable. In Splunk, go to **Settings -> Advanced Search -> Search macros** and create two macros in the app you will view the dashboard from:

| Macro | Definition |
|---|---|
| `mdo_index` | `index=mdo_stream` (or your Advanced Hunting stream index) |
| `mdo_incident_index` | `index=mdo_incidents` (or your Defender incidents index) |

These two values are the only things that change per environment. A ready-made `macros.conf` is included if you prefer to drop it into a Splunk app's `local/` folder (on Splunk Enterprise) instead of using the UI.

### 2. Import the dashboard

1. In Splunk, go to **Dashboards -> Create New Dashboard -> Dashboard Studio**, give it a name, choose the **Absolute** layout, select the **Light** theme, and click **Create**.
   > **Theme matters.** This dashboard is designed for the Light theme. Created with the Dark theme, the section header text renders white-on-white and is effectively invisible. Splunk Cloud defaults to Light; Splunk Enterprise can default to Dark, so choose Light. Already created it as Dark? Switch it with **Edit -> ... (More) -> Theme -> Light**, then **Save**.
2. Click the **Source** (`</>`) button, select all, delete, and paste the entire contents of `mdo-splunk-dashboard.json`. Click **Apply**, then **Save**.
3. Open the dashboard, set the time range and trend interval, and confirm the panels populate.

### Validate

Run these in **Search** to confirm data is arriving:

```
`mdo_index` category="AdvancedHunting-EmailEvents" | head 5
`mdo_incident_index` sourcetype="ms365:defender:incident" | head 5
```

The first returns email rows (with fields like `properties.ThreatTypes`); the second returns incidents, if you configured the incidents input.

## Troubleshooting

- **Every panel is empty.** The macros are not pointing at the right index, or the data is not flowing yet. Run the validation searches and confirm your input's destination index matches the macro.
- **Header text is invisible (white-on-white).** The dashboard was created with the Dark theme. Switch it to Light with **Edit -> ... (More) -> Theme -> Light**, then **Save**.
- **SOC Insights tab is empty.** The incidents index/macro is not set, or there are no Defender for Office 365 incidents in the selected time range.

## Notes

- **The only values you edit are the two macros.** Everything else is index-independent, so the dashboard is identical on Splunk Cloud and Splunk Enterprise.
- **Community example.** Improvements and bug reports are welcome - please open an issue or pull request on this repository. Support is community best-effort only, with no official Microsoft or Splunk support or SLA.

## License

Licensed under the [MIT License](LICENSE). Provided as-is, without warranty or support of any kind.
