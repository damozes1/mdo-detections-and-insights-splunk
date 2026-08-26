# Microsoft Defender for Office 365 - Detections and Insights (Splunk)

*A community example dashboard for Splunk.*

![Overview of the Microsoft Defender for Office 365 Detections and Insights dashboard for Splunk](images/overview-mdo-insights-for-splunk.png)

> *An independent community project, not endorsed by or affiliated with Microsoft or Splunk. Provided as-is under the [MIT license](LICENSE); product names and trademarks belong to their respective owners.*

## What this is

A Splunk Dashboard Studio dashboard that visualizes Microsoft Defender for Office 365 (MDO) email-security posture and detections, built on Microsoft Defender XDR Advanced Hunting data. It brings the same detection insights and visuals as the [Microsoft Sentinel workbook](https://github.com/Azure/Azure-Sentinel/blob/master/Solutions/Microsoft%20Defender%20XDR/Workbooks/MicrosoftDefenderForOffice365detectionsandinsights.json) of the same name to teams who run Splunk.

It is aimed at security teams who use Microsoft Defender for Office 365 and already stream its raw Advanced Hunting data into Splunk. Treat it as a starting point: install or import it, point it at your data, and adapt it to your environment.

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

> **How many add-ons?** On **Splunk Enterprise (self-hosted)**, app 6207 alone is enough - it streams both the Advanced Hunting data (its Microsoft Defender Event Hub input) and the Defender incidents (its Graph API input). On **Splunk Cloud**, app 3110 streams the Advanced Hunting data (over 443); add app 6207 only if you want incidents for the SOC Insights tab. 6207's Event Hub input uses native AMQP ports (5671/5672) that Splunk Cloud blocks by default, which is why 3110 handles the stream there. This is the add-on count, not the index count: the Advanced Hunting stream and the incidents still land in their own indexes (one macro each), so one add-on on Enterprise still means two indexes when you want the SOC Insights tab.

The dashboard expects the standard Advanced Hunting shape that both add-ons produce: events tagged `category="AdvancedHunting-<Table>"` with the row payload under `properties.*`.

Setting up the streaming pipeline (Event Hub, Entra app, Defender streaming, the add-on inputs) is out of scope for this repository. See Microsoft's and Splunk's own documentation:

- [Defender XDR Streaming API](https://learn.microsoft.com/defender-xdr/streaming-api)
- [Configure streaming to an Event Hub](https://learn.microsoft.com/defender-xdr/streaming-api-event-hub)
- [Splunk Add-on for Microsoft Cloud Services](https://splunkbase.splunk.com/app/3110) and [Splunk Add-on for Microsoft Security](https://splunkbase.splunk.com/app/6207)

## Set up the dashboard

Two ways to install: the packaged Splunk app, or a raw dashboard import. The app bundles the dashboard, its navigation, and the two macros; the JSON import is a quick paste into Dashboard Studio. Either way, the dashboard reads its data through two search macros (`mdo_index`, `mdo_incident_index`), so pointing those at your indexes is the one thing you set per environment.

### Option A - Install the packaged app

> **On Splunk Cloud:** if you don't see the **Install app from file** option (some Cloud stacks, such as single-instance trials, don't offer it), use **Option B** below instead.

1. Download the app package **`mdo_detections_insights-1.0.0.spl`**: use the [direct download](https://github.com/damozes1/mdo-detections-and-insights-splunk/releases/latest/download/mdo_detections_insights-1.0.0.spl), or open the [latest release](https://github.com/damozes1/mdo-detections-and-insights-splunk/releases/latest) and get it from the **Assets** section (it is a release asset, not a file in the repository tree).
2. In Splunk, go to **Apps -> Manage Apps -> Install app from file**, upload the `.spl`, and restart Splunk if prompted.
   > **Restart registers the app icon.** Splunk loads app static assets at startup, so the app's icon appears after a restart. The dashboard itself works immediately.
3. Open the app from the **Apps** menu and select the dashboard.
4. **Point the app at your data.** The app ships the two macros preset to `index=mdo_stream` and `index=mdo_incidents`. **Unless your data lands in exactly those indexes, the panels stay empty until you repoint them:**
   1. From Splunk's top menu bar (on any page), click **Settings**, then under **KNOWLEDGE** click **Advanced search**, then **Search macros**.
   2. On the Search macros page, find the **App** dropdown near the top-left. It often defaults to **Home (launcher)**, which is why the macros may not appear at first. Change it to **Microsoft Defender for Office 365 - Detections and Insights Dashboard**. The two macros `mdo_index` and `mdo_incident_index` then appear (they are app-scoped, so they only show when this app is selected).
   3. Click the macro name **`mdo_index`** and change its **Definition** to `index=<your Advanced Hunting stream index>` (example: `index=mdo_stream`). Click **Save**.
   4. (Optional, for the SOC Insights tab) click **`mdo_incident_index`** and set its **Definition** to `index=<your Defender incidents index>` (example: `index=mdo_incidents`), then **Save**.
   5. Reload the dashboard - the panels populate.
   > Not sure of your index name? In the app's **Search**, run `index=* category="AdvancedHunting-EmailEvents" | stats count by index` to find where your MDO stream lands.

### Option B - Import the dashboard JSON

1. In Splunk, go to **Dashboards -> Create New Dashboard -> Dashboard Studio**, give it a name, choose the **Absolute** layout, and click **Create**.
   > **Use the Light theme.** This dashboard is designed for Light - with Dark, the section header text renders white-on-white and is effectively invisible. In the dashboard editor's top toolbar, click the theme dropdown (it shows **Light** or **Dark**, between the zoom control and the **View** button) and choose **Light**. Splunk Cloud tends to default to Light; Splunk Enterprise to Dark.
2. Click the **Source** (`</>`) button, select all, delete, and paste the entire contents of [`mdo-splunk-dashboard.json`](mdo-splunk-dashboard.json) (open it on GitHub and use the **Raw** / copy / download button to grab the full file). Click **Apply**, then **Save**. Note which app you created the dashboard in (it is shown in the browser URL, e.g. `/app/search/...`); you will create the macros in that same app.
3. **Create the two macros in that same app.** From the top menu bar, click **Settings -> Advanced search -> Search macros**, then set the **App** dropdown to the app you created the dashboard in - for example, if you built it in **Search & Reporting**, select **Search & Reporting** in that dropdown. Click **New Search Macro** (top-right) and create both (leave the arguments field blank):

   | Name | Definition |
   |---|---|
   | `mdo_index` | `index=<your Advanced Hunting stream index>`  (example: `index=mdo_stream`) |
   | `mdo_incident_index` | `index=<your Defender incidents index>`  (example: `index=mdo_incidents`) |

   **Use your own index names** - almost nobody calls their index `mdo_stream`. Point each macro at the index where your MDO data actually lands (the discovery search in Option A step 4 finds your stream index). On Splunk Enterprise you can instead drop the included `macros.conf` into that app's `local/` folder.
4. Open the dashboard, set the time range and trend interval, and confirm the panels populate.

### Validate

Run these in **Search** to confirm data is arriving:

```
`mdo_index` category="AdvancedHunting-EmailEvents" | head 5
`mdo_incident_index` sourcetype="ms365:defender:incident" | head 5
```

The first returns email rows (with fields like `properties.ThreatTypes`); the second returns incidents, if you configured the incidents input.

## Troubleshooting

- **Every panel is empty.** The macros are not pointing at the right index, or the data is not flowing yet. Run the validation searches and confirm your input's destination index matches the macro.
- **Header text is invisible (white-on-white).** The dashboard is on the Dark theme. In the dashboard editor's top toolbar, open the theme dropdown (shows **Light / Dark**, next to the zoom control) and choose **Light**, then **Save**.
- **SOC Insights tab is empty.** The incidents index/macro is not set, or there are no Defender for Office 365 incidents in the selected time range.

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

## Notes

- **The only values you edit are the two macros.** Everything else is index-independent, so the dashboard is identical on Splunk Cloud and Splunk Enterprise.
- **Community example.** Improvements and bug reports are welcome - please open an issue or pull request on this repository. Support is community best-effort only, with no official Microsoft or Splunk support or SLA.

## License

Licensed under the [MIT License](LICENSE). Provided as-is, without warranty or support of any kind.
