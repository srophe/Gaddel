# Gaddel site usage

## Estimated requests per year

| Site | Estimated requests per year | Measured at |
|---|---:|---|
| Logar Andes | 83.2 million | ALB (answered by the app) |
| Architectura Sinica | 43.0 million | ALB (answered by the app) |
| Syriaca.org | 38.8 million | CloudFront |
| SPEAR | 22.4 million | CloudFront |
| Beth Qatraye gazetteer | 19.7 million | ALB (answered by the app) |
| Syriac Corpus | about 17.6 million (low confidence) | CloudFront |
| Caesarea Maritima | 14.0 million | CloudFront |
| Architectura Sinica dev (legacy) | 11.5 million | ALB (answered by the app) |
| GEDSH | about 9.2 million (low confidence) | CloudFront |
| British Library | about 6.4 million (low confidence) | CloudFront |
| Hugoye | 4.8 million | CloudFront |
| Gaddel Translations | 4,900 | CloudFront |
| Architectura Sinica (new dev) | 2,800 | CloudFront |
| SPARQL endpoint  | 487,000 | API Gateway |

How the estimates were made:
- **Most sites:** the actual total for the last 12 months (December 2025 to November 2026). SPEAR, Translations and the new Architectura Sinica site are also actual 12-month totals, although SPEAR's is dominated by a few bursts (4.9M in May 2026 alone).
- **Syriac Corpus, GEDSH and British Library** moved from the ALB to CloudFront in autumn 2026, so they have only two full CloudFront months. Their estimate is the October and November 2026 average times 12. These are the least reliable figures and swing with single busy days. Requests to previous sites-- the ALB requests answered-- breakdown is below.
- **Legacy ECS sites** (Logar Andes, Architectura Sinica, Beth Qatraye) use requests answered by the application, which excludes the requests the load balancer rejected itself. The Architectura Sinica dev figure is the same measure.
- **The two measures are not comparable.** A CloudFront request is any file fetched (pages, JSON, images), and an ALB request is one call to the application server. Bots are included in both. See the sections below for what each number does and does not mean.
- The SPARQL endpoint is shown for reference. It is called by Syriaca and SPEAR, so do not add it to their totals.

## Gaddel site usage: CloudFront requests, November 2026
Window: 2026-11-01 to 2026-11-30 (one full calendar month, 30 days, UTC). Retrieved 2026-12-14.

## Requests by site

| Site | Domains on the distribution | Requests (Nov 2026) | Avg per day |
|---|---|---|---:|
| Syriaca.org | syriaca.org, www.syriaca.org, dev.syriaca.org | 3,915,480 | 130,516 |
| SPEAR (Spear-Prosop) | spear-prosop.org, dev.spear-prosop.org |  2,356,774 |78,559 |
| Caesarea Maritima | caesarea-maritima.org | 1,109,235 | 36,974 |
| Syriac Corpus | syriaccorpus.org, dev.syriaccorpus.org | 855,778 | 28,526 |
| GEDSH | gedsh.bethmardutho.org  | 849,026 | 28,301 |
| British Library (Syriac) | bl.syriac.uk, dev-bl.syriac.uk | 642,840 | 21,428 |
| Hugoye | hugoye.bethmardutho.org | 461,563 | 4.5% | 15,385 |
| Gaddel Translations | gaddel-translations.vanderbilt-digital-lab.io | 2,282 | 76 |
| Architectura Sinica (new site) | architecturasinica.vanderbilt-digital-lab.io | 220 | 7 |
| **Total** | | | **10,193,198** | 339,773 |

```text
Syriaca.org         ████████████████████████████████████████████ 3,915,480
SPEAR               ██████████████████████████▌                  2,356,774
Caesarea Maritima   ████████████▌                                1,109,235
Syriac Corpus       █████████▌                                     855,778
GEDSH               █████████▌                                     849,026
British Library     ███████▏                                       642,840
Hugoye              █████▏                                         461,563
Translations        ▏                                                2,282
Architectura Sinica ▏                                                  220
```

```mermaid
xychart-beta
    title "CloudFront requests per site, November 2026 (thousands)"
    x-axis ["Syriaca", "SPEAR", "Caesarea", "Corpus", "GEDSH", "BL", "Hugoye"]
    y-axis "Requests (thousands)" 0 --> 4500
    bar [3915, 2357, 1109, 856, 849, 643, 462]
```

Translations (2,282) and Architectura Sinica (220) are left off because they are too small to see.

## Source of the data

- **Metric:** the CloudWatch metric `Requests` in the `AWS/CloudFront` namespace, statistic `Sum`, dimensions `DistributionId` and `Region=Global`.
- **How it was pulled:** one `aws cloudwatch get-metric-statistics` call per distribution per metric, with a one-day period for the 450 days ending 2026-12-14 (`site-usage-daily.csv`). The monthly figure is the sum of the 30 daily values from 2026-11-01 to 2026-11-30. CloudWatch returns no data point for a day with no requests, so those days count as zero: Translations had requests on 14 of the 30 days and Architectura Sinica on 5.
- **Which sites:** the 9 CloudFront distributions that serve Gaddel static sites. 
- **Cost and setup:** these metrics are free and on by default. No logging had to be enabled to get them.


## What the numbers mean

A "request" is one HTTP request that reached CloudFront. That includes HTML pages, JSON data files, JavaScript, CSS, images and fonts. One person opening one page typically produces several requests. A search done in the browser against JSON files also produces requests, one per JSON file fetched.

These figures show use. They are **not** page views, visits or unique users.

## Limitations

1. **Requests are not visits.** There is no breakdown by page, record or visitor. A single page view can generate dozens of asset requests, and the ratio differs by site. Comparing sites by request count favors sites with heavier pages or more JSON files per search.
2. **Bots are included.** Crawlers, scrapers and monitoring all count. A sampled syriaccorpus WAF log entry shows the bot-control rule `TGT_TokenAbsent` matching (in count mode), which means the request carried no bot-control token, as a script would not. I did not measure the bot share. The share of human traffic is unknown. Traffic from AI and search crawlers can be large for sites with many record pages.
3. **Cache behavior is not separated.** Requests served from the CloudFront cache and requests that reached S3 are counted together. Blocked requests (WAF) are counted as requests too.
4. **Single monthly total.** There is no daily or weekly trend in this table (daily values are in `site-usage-daily.csv`). A single busy day, a crawler burst, or a deploy with cache invalidation can skew it. The sites may have seasonal use (term time, conferences).
5. **No geography, referrers, devices or time of day.** CloudWatch metrics do not include them. As of today none of the 10 distributions has access logging, so these cannot be reconstructed for any past period.
6. **Search usage is invisible in this data.** Most searching is done client side against JSON files, not through the API and OpenSearch. That has two consequences:
   - Search queries and filters never reach AWS, so they are in no log. Only client-side analytics can record them. 
   - CloudFront access logs will show which JSON files are fetched, which gives a rough signal of search activity (for example, a request for a large index file), but not what was searched for, but requests data do reflect user activity on sites.
7. **Sites served from two places.** Several of these domains (syriaca.org, syriaccorpus.org, caesarea-maritima.org, gedsh.bethmardutho.org, bl.syriac.uk, spear-prosop.org) also appear in the legacy ALB listener rules (ECS Srophe apps). The ALB metrics (see the legacy sites section) show no traffic for Syriaca, Caesarea and SPEAR, so the table above is complete for them. Syriac Corpus, British Library and GEDSH moved from the ALB to CloudFront during Oct to Nov 2026, so older ALB history for them is separate.
8. **Low-traffic distributions.** The 2,282 and 220 request figures for Translations and Architectura Sinica are on their `vanderbilt-digital-lab.io` domains-- they are still dev sites. The Architectura Sinica site (`architecturasinica.org`) is not on CloudFront, so the 220 does not describe its usage.
9. **Metric timing.** CloudWatch may lag by several minutes. The last few minutes before retrieval may be missing.
10. **Retention.** CloudWatch keeps 1-hour data points for 15 months, and the daily values for 450 days are in `site-usage-daily.csv`.

## Monthly history (about 15 months)

Daily values are in `site-usage-daily.csv` (columns: date, site, requests, bytes_downloaded; 450 days back from 2026-12-14). Same source and metric as above, one-day period. 2026-12 is a partial month (to 12-13). A site's first month is partial where its distribution is newer than the 450-day window.

| Month | Syriaca | Corpus | British Library | GEDSH | Caesarea | Hugoye | SPEAR | Translations | Arch. Sinica |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2025-09* | 918,213 | 0 | 0 | 0 | 210,763 | 1,893 | 871,168 | 0 | 0 |
| 2025-10 | 1,907,021 | 0 | 0 | 0 | 256,145 | 48,675 | 1,610,631 | 0 | 0 |
| 2025-11 | 2,102,240 | 0 | 0 | 0 | 1,147,002 | 230,289 | 1,413,546 | 0 | 0 |
| 2025-12 | 2,702,236 | 0 | 0 | 0 | 1,112,628 | 293,459 | 945,443 | 0 | 0 |
| 2026-01 | 3,268,419 | 0 | 0 | 0 | 1,457,337 | 323,187 | 972,547 | 0 | 0 |
| 2026-02 | 2,911,308 | 551 | 1,895 | 0 | 1,441,130 | 352,938 | 2,314,693 | 0 | 0 |
| 2026-03 | 3,158,173 | 912 | 15,115 | 21,758 | 1,709,921 | 320,354 | 635,248 | 0 | 0 |
| 2026-04 | 3,069,045 | 1,072 | 10,407 | 52,717 | 1,145,412 | 370,238 | 331,460 | 0 | 0 |
| 2026-05 | 4,019,413 | 431 | 10,892 | 111,973 | 937,328 | 363,955 | 4,887,139 | 1,123 | 707 |
| 2026-06 | 4,414,440 | 339 | 9,411 | 67,373 | 685,107 | 321,530 | 3,939,722 | 447 | 574 |
| 2026-07 | 2,853,333 | 238 | 12,691 | 48,833 | 775,620 | 511,256 | 3,896,793 | 393 | 117 |
| 2026-08 | 2,545,355 | 351 | 28,258 | 91,390 | 1,143,337 | 493,936 | 1,470,849 | 252 | 39 |
| 2026-09 | 2,728,659 | 2,507 | 1,206,310 | 103,404 | 1,289,927 | 559,632 | 374,456 | 153 | 413 |
| 2026-10 | 3,210,326 | 2,078,921 | 426,622 | 688,154 | 1,211,155 | 440,922 | 303,606 | 247 | 695 |
| 2026-11 | 3,915,480 | 855,778 | 642,840 | 849,026 | 1,109,235 | 461,563 | 2,356,774 | 2,282 | 220 |
| 2026-12* | 2,024,872 | 1,121,329 | 455,015 | 376,538 | 223,108 | 176,061 | 141,215 | 517 | 1 |

\* partial month.

Observations (not verified against causes):
- Traffic is bursty. SPEAR went from 4.9M (May 2026) to 0.3M (Oct 2026). The British Library site recorded 613,954 requests on 2026-09-28 and 475,395 on 2026-09-29, against 61,045 on its next-busiest day. Spikes of this shape are typical of crawlers, but this is not confirmed.
- Syriac Corpus, British Library and GEDSH have little traffic before their launch months (Feb to Oct 2026) on the new Gaddel architecture. Their numbers reflect when the sites went live or DNS moved, not usage growth.
- Syriaca.org is steady at roughly 2.5M to 4.4M requests per month.

## Can bot traffic be distinguished from human traffic?

Partly. No source separates them exactly. The table below shows the best evidence available today, which is the WAF log for the Syriac Corpus distribution (the only distribution with WAF logging and Bot Control).

### Syriac Corpus, last 14 days

Window covers 1,198,163 requests evaluated by WAF. 1,184,691 were allowed and 13,472 (1.1%) were blocked.

| Bot Control label | Requests | Share of 1,198,163 |
|---|---:|---:|
| Verified bot (identity confirmed, e.g. Googlebot, Bingbot, Applebot) | 21,338 | 1.8% |
| Non-browser user agent (declares itself as a tool or library) | 19,592 | 1.6% |
| Automated browser (headless or driven browser) | 4,341 | 0.4% |
| Known bot data center | 718 | 0.06% |

Bot categories identified, by request: search engine 16,183; social media 4,533; AI crawlers 3,974; monitoring 2,938; HTTP library 1,331; SEO 1,173; miscellaneous 991; content fetcher 291; archiver 155; scraping framework 74; advertising 8. Total 31,651 (2.6%).

Named bots seen include Applebot (12,715 requests in the top label combination), Facebook (4,311), UptimeRobot (about 2,900), Googlebot (1,457), Bingbot (1,154), ChatGPT-User (1,795), PerplexityBot (711), curl (692) and SemrushBot (579). The totals overlap, because one request can carry several labels. Another 1,129,390 requests (94.3%) carry only a "token absent" label, meaning no bot signal fired.

### What this tells us and what it does not

- **Identified bots are at least about 3% of traffic on this site.** That counts only bots that announce themselves or that Bot Control recognizes by signature at the COMMON inspection level.
- **The 94% is not confirmed human.** It means "no bot signal". Scrapers that send a browser user agent, rotate IPs, or run a real headless browser pass as unlabeled. Spikes like the ones in the monthly table can hide in there. The sampled rate-limit rule (1,000 requests per 5 minutes per IP) and the 13,472 blocks show some abusive traffic does appear.
- **Other sites have no such labels.** Of the 9 sites, only Syriac Corpus logs WAF data. The other eight cannot be split today. 
- **The WAF labels come from WAF-evaluated requests, which are all requests to that distribution, including images and JSON.** Counts are requests, not people.


## Legacy sites 

### Source

- **Metrics:** CloudWatch namespace `AWS/ApplicationELB`, load balancer `app/Divinity-Srophe-ALB/aeeba3de78184294`. `RequestCount` was read per target group, with a 1-day period for 450 days (`legacy-usage-daily.csv`). Response-code counts (`HTTPCode_Target_*`, `HTTPCode_ELB_*`), `ProcessedBytes` and `NewConnectionCount` were read for November 2026 (daily periods summed).
- **WAF:** CloudWatch namespace `AWS/WAFV2`, web ACL `Srophe-ALB-WAF`. These are rule-level counts only, because the ACL has no logging.
- **Site mapping:** each target group was matched to its host names through the ALB listener rules (host-header conditions), not guessed from names.
- **No logging exists on this ALB or its ACL.** No access logs, no per-URL data, and the numbers cannot be split by host name within a target group.

### Which sites still use the ALB

| Site | Hosts routed to the target group | Target group | Status |
|---|---|---|---|
| Logar Andes | logarandes.org, www.logarandes.org | Srophe-Logar-TargetGroup | Live |
| Architectura Sinica | architecturasinica.org, test.architecturasinica.org | Srophe-Tcadrt-TargetGroup | Live. `www.architecturasinica.org` is a redirect. |
| Architectura Sinica (dev) | dev.architecturasinica.org | Srophe-Tcadrt-TargetGroup-Dev | Live |
| Beth Qatraye gazetteer | bqgazetteer.bethmardutho.org | Srophe-Bethqatraye-TargetGroup | Live |
| Syriac Corpus | syriaccorpus.org, dev.syriaccorpus.org | Srophe-Syriaccorpus-TargetGroup and Srophe-Syrcorp-Targetgroup-Dev | No traffic since Oct/Nov 2026 |
| British Library | bl.syriac.uk | Srophe-Britlib-TargetGroup-Dev | No traffic since Oct 2026 |
| GEDSH | gedsh.bethmardutho.org | Srophe-EGedsh-TargetGroup | No traffic since Nov 2026 |
| Syriaca, Caesarea, SPEAR | | Srophe-syriacaorg, -Caesarea, -Spear | No data points in the 15-month window |

The retired rows match the CloudFront data above: those sites' CloudFront traffic starts as their ALB traffic stops. For Syriaca, Caesarea and SPEAR, the ALB shows no traffic at all, so their CloudFront counts above are not missing ALB traffic.

### Requests per target group, November 2026 (2026-11-01 to 2026-11-30)

Two measures are shown. `RequestCount` is requests the ALB routed to a target group. "Answered by app" is the number of responses the application itself returned (2xx, 3xx, 4xx, 5xx from targets). Both are sums of the daily values in `legacy-usage-answered-daily.csv`.

| Site | RequestCount | Share | Answered by app | Share | Answered / routed |
|---|---:|---:|---:|---:|---:|
| Logar Andes | 19,342,854 | 53.8% | 8,628,468 | 63.4% | 44.6% |
| Architectura Sinica (dev) | 11,655,876 | 32.4% | 1,149,885 | 8.5% | 9.9% |
| Beth Qatraye | 2,686,667 | 7.5% | 1,637,579 | 12.0% | 60.9% |
| Architectura Sinica (prod) | 2,241,906 | 6.2% | 2,186,481 | 16.1% | 97.5% |
| **Total** | **35,927,303** | 100% | **13,602,413** | 100% | 37.9% |

```text
RequestCount (millions)          Answered by app (millions)
Logar        ████████████████████ 19.3   █████████ 8.63
ArchSin dev  ████████████ 11.7           █▏ 1.15
Beth Qatraye ██▊ 2.7                     █▋ 1.64
ArchSin prod ██▎ 2.2                     ██▎ 2.19
```

### Monthly RequestCount (about 15 months)

Columns: total ALB, then each target group. 2025-09 and 2026-12 are partial months. Retired columns show where traffic ended.

| Month | ALB total | Logar | Arch. Sinica prod | Arch. Sinica dev | Beth Qatraye | BL (bl.syriac.uk) | Corpus | GEDSH |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 2025-09* | 6,926,349 | 3,545,413 | 522,394 | 269,003 | 811,296 | 1,132,513 | 388,768 | 256,797 |
| 2025-10 | 14,061,794 | 1,561,996 | 5,777,163 | 2,060,014 | 1,509,736 | 1,636,120 | 1,104,974 | 411,033 |
| 2025-11 | 30,735,325 | 2,737,570 | 15,556,380 | 812,667 | 1,288,780 | 5,404,976 | 4,522,053 | 411,598 |
| 2025-12 | 17,753,067 | 1,426,695 | 8,832,374 | 719,327 | 1,538,743 | 3,501,930 | 1,137,584 | 585,489 |
| 2026-01 | 14,527,201 | 2,574,775 | 4,554,197 | 767,463 | 1,352,352 | 3,591,034 | 1,147,571 | 538,243 |
| 2026-02 | 12,294,973 | 1,828,972 | 2,966,640 | 684,911 | 1,562,814 | 3,473,790 | 1,376,308 | 398,212 |
| 2026-03 | 17,293,442 | 6,192,965 | 2,972,985 | 795,214 | 1,551,749 | 3,492,535 | 1,941,739 | 346,255 |
| 2026-04 | 28,968,490 | 13,869,431 | 6,030,033 | 830,351 | 1,925,578 | 3,348,366 | 2,613,529 | 351,225 |
| 2026-05 | 16,773,699 | 4,733,795 | 3,086,189 | 862,004 | 1,799,870 | 3,643,886 | 2,288,789 | 359,166 |
| 2026-06 | 16,343,835 | 4,365,166 | 1,738,991 | 2,643,603 | 1,959,233 | 2,865,638 | 2,315,848 | 455,356 |
| 2026-07 | 33,821,181 | 9,686,970 | 5,063,795 | 10,471,052 | 1,614,506 | 4,018,733 | 2,578,721 | 387,404 |
| 2026-08 | 71,330,022 | 18,892,480 | 28,874,696 | 4,697,317 | 1,948,410 | 5,203,197 | 11,355,808 | 358,466 |
| 2026-09 | 36,177,290 | 10,643,546 | 4,117,279 | 1,714,651 | 595,566 | 7,851,906 | 10,863,156 | 391,186 |
| 2026-10 | 43,728,249 | 29,481,321 | 3,322,496 | 5,209,143 | 3,584,425 | 0 | 2,071,454 | 59,410 |
| 2026-11 | 35,927,303 | 19,342,854 | 2,241,906 | 11,655,876 | 2,686,667 | 0 | 0 | 0 |
| 2026-12* | 21,591,359 | 10,939,534 | 1,484,444 | 7,984,766 | 1,182,615 | 0 | 0 | 0 |

### Findings (November 2026)

ALB-wide totals for the month (daily periods summed):

| Measure | November 2026 | Share of requests |
|---|---:|---:|
| `RequestCount` (ALB-wide) | 34,543,413 | 100% |
| Answered by the application (2xx 13,811,418; 3xx 40,474; 4xx 118,358; 5xx 14,928) | 13,985,178 | 40.5% |
| 4XX generated by the ALB itself (`HTTPCode_ELB_4XX_Count`) | 20,327,597 | 58.8% |
| 5XX generated by the ALB itself (`HTTPCode_ELB_5XX_Count`) | 764,193 | 2.2% |
| New connections | 59,774,543 | 1.7 per request |
| Data processed | 123.5 GB | |
| WAF blocked (`Srophe-ALB-WAF`) | 425,666 | 1.2% of the 36,664,410 WAF-evaluated |
| WAF allowed | 36,238,744 | |

```text
Where November's 34.5M ALB requests ended up (millions)
Answered by the application    ████████████████████                     14.0 (40.5%)
4XX generated by the ALB       █████████████████████████████            20.3 (58.8%)
5XX generated by the ALB       █▏                                        0.8 (2.2%)
```

The three shares add to 101.5% of `RequestCount`, because the ALB-generated and application-answered counts come from separate metrics that do not reconcile exactly.

- **Most ALB requests never reach the application.** In November the targets answered 14.0M of 34.5M requests. The ALB itself generated 20.3M 4XX and 0.8M 5XX responses. Typical causes are malformed requests, rejected requests, and clients that close the connection early (status 460). The metric does not say which, and without ALB access logs the cause cannot be found. About 59.8M new connections for 34.5M requests fits scanners or clients that open and abandon connections.
- **By site, the unanswered share varies widely.** Architectura Sinica prod answered 97.5% of its routed requests. Beth Qatraye answered 60.9%, Logar Andes 44.6%, and Architectura Sinica dev only 9.9% (1.15M answered of 11.66M routed). Dev traffic is almost entirely unanswered requests, so it should not be read as usage.
- **Application-answered requests are the better usage measure.** On that basis Logar Andes is largest (8.63M), then Architectura Sinica prod (2.19M), then Beth Qatraye (1.64M), then Architectura Sinica dev (1.15M). Even these include bots.
- **WAF (`Srophe-ALB-WAF`):** 425,666 blocked. Bot Control blocked 308,804, the IP reputation list 107,781, and the rate-limit rule 9,081. The ACL has no log destination, so the blocks cannot be itemized by bot type or by site, and the bot analysis done for Syriac Corpus cannot be repeated here.
- **Server errors from the application (5xx):** Beth Qatraye 9,395 (0.57% of its answered requests), Architectura Sinica prod 6,321 (0.29%), Logar Andes 109, Architectura Sinica dev 32. In total the application returned 14,928 5xx responses in November.
- **Volume bursts:** the ALB peaked at 71.3M in August 2026 and 43.7M in October (driven by Logar Andes at 29.5M). November (35.9M by target-group sum) is lower than October. These spikes are unexplained.

### Legacy sites: 12-month history of requests answered by the app

Same ALB metrics as above (`HTTPCode_Target_2XX/3XX/4XX/5XX_Count` per target group, one-day period, 450 days back). Daily values are in `legacy-usage-answered-daily.csv` (routed requests, 2xx, 3xx, 4xx, 5xx and the answered total per site per day). CloudWatch keeps these ALB metrics for 15 months, so about 15 months is the most that exists.

**12 months, December 2025 to November 2026**

| Site | Requests routed | Answered by the app | Answered share |
|---|---:|---:|---:|
| Logar Andes | 123,038,970 | 83,154,017 | 68% |
| Architectura Sinica (prod) | 73,801,581 | 42,990,485 | 58% |
| Beth Qatraye | 22,119,913 | 19,673,337 | 89% |
| Architectura Sinica (dev) | 41,050,912 | 11,503,825 | 28% |
| **Total** | **260,011,376** | **157,321,664** | 61% |

**Monthly answered by the app** (2025-09 and 2026-12 are partial months)

| Month | Logar | Arch. Sinica prod | Arch. Sinica dev | Beth Qatraye | Total |
|---|---:|---:|---:|---:|---:|
| 2025-09* | 3,093,241 | 507,322 | 268,648 | 810,646 | 4,679,857 |
| 2025-10 | 1,561,554 | 5,764,031 | 2,057,286 | 1,507,858 | 10,890,729 |
| 2025-11 | 2,737,389 | 15,481,994 | 812,519 | 1,288,296 | 20,320,198 |
| 2025-12 | 1,423,756 | 8,827,051 | 719,074 | 1,538,571 | 12,508,452 |
| 2026-01 | 2,452,786 | 4,397,052 | 760,680 | 1,352,103 | 8,962,621 |
| 2026-02 | 1,421,446 | 2,875,981 | 684,856 | 1,562,152 | 6,544,435 |
| 2026-03 | 5,740,612 | 2,907,103 | 795,000 | 1,550,879 | 10,993,594 |
| 2026-04 | 9,027,044 | 5,979,108 | 828,787 | 1,923,766 | 17,758,705 |
| 2026-05 | 4,719,515 | 2,078,054 | 853,263 | 1,798,767 | 9,449,599 |
| 2026-06 | 4,362,346 | 1,682,969 | 698,350 | 1,958,978 | 8,702,643 |
| 2026-07 | 8,231,909 | 3,040,016 | 480,028 | 1,614,263 | 13,366,216 |
| 2026-08 | 9,760,661 | 3,170,870 | 747,149 | 1,809,863 | 15,488,543 |
| 2026-09 | 7,307,659 | 2,711,985 | 853,322 | 595,192 | 11,468,158 |
| 2026-10 | 20,077,815 | 3,133,815 | 2,933,431 | 2,331,224 | 28,476,285 |
| 2026-11 | 8,628,468 | 2,186,481 | 1,149,885 | 1,637,579 | 13,602,413 |
| 2026-12* | 2,427,991 | 1,384,280 | 177,552 | 746,098 | 4,735,921 |

Notes:
- Answered requests are steadier than routed requests but still bursty. The largest month was October 2026 (28.5M), driven by Logar Andes (20.1M). Architectura Sinica prod peaked in November 2025 (15.5M).
- The share of requests the app answers varies by site and over time, so a high routed count does not mean high usage. In November 2026, Architectura Sinica dev answered only 9.9% of its requests.
- These counts include bots, and the Beth Qatraye dip in September 2026 (0.6M) is unexplained.
- Anything older than about 15 months is no longer in CloudWatch. Per-page, country and visitor detail does not exist for any period, because the ALB has no access logs.

### Limitations specific to the legacy sites

1. **No visit, page, host or country data.** CloudWatch counts requests per target group only. Several host names share one group.
2. **ALB-wide and per-target-group counts differ.** The ALB-wide `RequestCount` for November (34,543,413) is about 4% lower than the sum of the four target groups (35,927,303), and the answered counts differ by about 3% (13,985,178 ALB-wide against 13,602,413 by site). CloudWatch does not reconcile the two views exactly. Per-site comparisons use the target-group numbers.
3. **Dev and test hosts are included** where they share a target group (`test.architecturasinica.org` is in the production group).
4. **ECS container logs not analyzed.** CloudWatch log groups exist for the three ECS apps (`ecs/SropheLogar`, `ecs/SropheTcadrt`, `ecs/DevTcadrt`, `ecs/SropheBethqatraye`, 1 to 7 days retention). I did not open them. They are application logs and probably do not hold per-request data, and with 1 to 7 days of retention they would add little history.
5. **Bots and the cause of the unanswered requests are unknown** until ALB access logs are enabled.

## SPARQL endpoint and Neptune database (Syriaca and SPEAR)

### How the endpoint is built

```text
client -> sparql.vanderbilt.edu -> API Gateway HTTP API "NeptunePublicAPI" (5j6diw4i0h)
       -> VPC link -> internal Network Load Balancer vu-li-Neptu-1KG2JNRELLKD7
       -> Neptune cluster "triplestore1" (reader instance, db.t3.medium)
```

- Routes: `GET /sparql`, `POST /sparql` and `OPTIONS /sparql`. Stage `$default`, throttle 10 requests per second with a burst of 20.
- The Lambda `vu-library-rl-sparq-api-gate-NeptuneLambdaFunction-...` only registers the reader's IP addresses with the load balancer. It does not see queries. Its 2.4 GB log group has no usage records.
- There is no WAF, no API access log, no detailed API metrics, and no Neptune log export (audit or slow query) on this stack.

### Source

- **API Gateway** (`AWS/ApiGateway`, ApiId 5j6diw4i0h): `Count`, `4xx`, `5xx`, `DataProcessed`, `Latency`, daily sums or averages, 450 days.
- **Network Load Balancer** (`AWS/NetworkELB`): `NewFlowCount`, one flow per client connection.
- **Neptune** (`AWS/Neptune`, cluster `triplestore1`): `SparqlRequestsPerSec`, `SparqlClientErrorsPerSec`, `SparqlServerErrorsPerSec` and `CPUUtilization` on each instance. I converted the per-second rate to a daily estimate by multiplying the daily average by 86,400.
- **Not used:** the Neptune `SparqlRequests` and `SparqlErrors` metrics. They are running counters since the instance started, so summing them gives meaningless totals (about 54 billion requests). Do not use them.
- Daily values are in `sparql-usage-daily.csv` (API, load balancer, CPU) and `neptune-sparql-daily.csv` (API count next to the Neptune estimates). The first date is 2025-09-19, the oldest CloudWatch keeps.

### November 2026

Window: 2026-11-01 to 2026-11-30 (30 days). Same sources as below. All figures are for `sparql.vanderbilt.edu`, the only public path to the Neptune database, and cover Syriaca and SPEAR combined.

| Measure | November 2026 | Average per day |
|---|---:|---:|
| Requests to the endpoint (API Gateway `Count`) | 41,430 | 1,381 |
| Client connections at the load balancer (`NewFlowCount`) | 37,433 | 1,248 |
| Neptune reader SPARQL requests (estimate) | 37,452 | 1,248 |
| Neptune writer SPARQL requests (estimate) | 0 | 0 |
| 4xx responses | 219 | 7 |
| 5xx responses | 431 | 14 |
| Neptune SPARQL client errors (estimate) | 257 | 9 |
| Neptune SPARQL server errors (estimate) | 15 | 0.5 |
| Data processed | 0.149 GB | 5 MB |
| Average latency (weighted by requests) | about 1.42 s | |
| Reader CPU, daily average of averages | 10.4% | |
| Reader CPU, highest daily peak | 99.9% | |

Busiest days: 2026-11-10 (2,766), 2026-11-17 (2,474), 2026-11-29 (1,988), 2026-11-18 (1,822), 2026-11-16 (1,796). Median day: 1,290. Quietest day: 2026-11-24 (755).

Reader CPU reached 100% on 2026-11-18, 11-19, 11-20 and 11-21. On 11-18 the endpoint returned 388 5xx errors (90% of the month's 431), and a further 42 on the next three days. After 11-21 CPU returned to normal. I did not find the cause. A heavy query or a burst of queries on the small reader instance is consistent with this pattern, but the metrics do not show which. The requests the Neptune reader counted were also lower than the API count on 11-10 (1,446 against 2,766) and 11-17 to 11-18, which suggests some requests were rejected or timed out before reaching the database.

```text
Daily requests to the SPARQL endpoint, November 2026 (API Gateway count)
11-01 ████████████████                          1,117   CPU max 23%
11-02 ███████████████▌                          1,092   CPU max 19%
11-03 ████████████████▌                         1,174   CPU max 19%
11-04 ███████████████████████                   1,614   CPU max 19%
11-05 ████████████████▌                         1,154   CPU max 19%
11-06 ██████████████████▌                       1,282   CPU max 20%
11-07 ███████████████████▌                      1,368   CPU max 18%
11-08 ███████████████████                       1,331   CPU max 22%
11-09 █████████████████                         1,189   CPU max 28%
11-10 ████████████████████████████████████████  2,766   CPU max 72%
11-11 ███████████████████████                   1,618   CPU max 24%
11-12 ████████████████                          1,111   CPU max 21%
11-13 ███████████████                           1,067   CPU max 22%
11-14 ████████████████████                      1,408   CPU max 24%
11-15 ███████████████████▌                      1,368   CPU max 32%
11-16 █████████████████████████▌                1,796   CPU max 38%
11-17 ███████████████████████████████████▌      2,474   CPU max 36%
11-18 ██████████████████████████                1,822   CPU max 100%
11-19 ███████████████▌                          1,078   CPU max 100%
11-20 █████████████▌                              950   CPU max 100%
11-21 ████████████████▌                         1,148   CPU max 100%
11-22 █████████████▌                              964   CPU max 29%
11-23 ███████████████████▌                      1,374   CPU max 22%
11-24 ██████████▌                                 755   CPU max 71%
11-25 ██████████████████▌                       1,290   CPU max 23%
11-26 ███████████████████▌                      1,367   CPU max 31%
11-27 █████████████████                         1,202   CPU max 45%
11-28 ███████████████████▌                      1,358   CPU max 22%
11-29 ████████████████████████████▌             1,988   CPU max 28%
11-30 █████████████████                         1,205   CPU max 25%
```

```mermaid
xychart-beta
    title "SPARQL endpoint requests per day, November 2026"
    x-axis ["01", "02", "03", "04", "05", "06", "07", "08", "09", "10", "11", "12", "13", "14", "15", "16", "17", "18", "19", "20", "21", "22", "23", "24", "25", "26", "27", "28", "29", "30"]
    y-axis "Requests" 0 --> 3000
    bar [1117, 1092, 1174, 1614, 1154, 1282, 1368, 1331, 1189, 2766, 1618, 1111, 1067, 1408, 1368, 1796, 2474, 1822, 1078, 950, 1148, 964, 1374, 755, 1290, 1367, 1202, 1358, 1988, 1205]
```

Weekly view of the same data:

| Week | Requests | Average per day |
|---|---:|---:|
| Nov 1 to 7 | 8,801 | 1,257 |
| Nov 8 to 14 | 10,490 | 1,498 |
| Nov 15 to 21 | 10,636 | 1,519 |
| Nov 22 to 28 | 8,310 | 1,187 |
| Nov 29 to 30 | 3,193 | 1,596 |

The API Gateway and Neptune reader figures agree to within 10% for the month (41,430 against 37,452). Syriaca and SPEAR cannot be separated, because the endpoint has no request log. The monthly history table further down shows November against the earlier months.

### Results (all periods)

**Requests to the SPARQL endpoint**

| Period | Requests | 4xx | 5xx | Data processed | Avg latency |
|---|---:|---:|---:|---:|---:|
| 12 months (2025-12-01 to 2026-11-30) | 487,425 | 4,455 | 1,177 | 1.55 GB | about 1.46 s |
| November 2026 | 41,430 | 219 | 431 | 0.15 GB | about 1.42 s |
| Whole window (2025-09-19 to 2026-12-12) | 627,119 | 5,629 | 1,887 | 2.12 GB | about 1.55 s |

Typical day: 1,181 requests (median over the 12 months), with a range from 615 (2026-03-28) to 6,445 (2026-06-05). That is roughly one request every 70 seconds on average, well below the 10 per second throttle.

**Monthly** (2025-09 and 2026-12 are partial months)

| Month | API requests | 4xx | 5xx | Data (GB) | Neptune reader estimate |
|---|---:|---:|---:|---:|---:|
| 2025-09* | 10,904 | 128 | 0 | 0.03 | 10,903 |
| 2025-10 | 49,270 | 479 | 290 | 0.14 | 48,986 |
| 2025-11 | 50,942 | 445 | 235 | 0.30 | 22,837 |
| 2025-12 | 42,910 | 271 | 202 | 0.15 | 35,865 |
| 2026-01 | 42,487 | 255 | 8 | 0.13 | 42,409 |
| 2026-02 | 31,378 | 558 | 1 | 0.09 | 31,378 |
| 2026-03 | 33,916 | 247 | 78 | 0.13 | 33,914 |
| 2026-04 | 30,265 | 256 | 0 | 0.09 | 30,261 |
| 2026-05 | 46,851 | 336 | 2 | 0.14 | 46,845 |
| 2026-06 | 51,024 | 288 | 1 | 0.15 | 51,025 |
| 2026-07 | 37,704 | 205 | 8 | 0.11 | 37,706 |
| 2026-08 | 41,830 | 825 | 45 | 0.12 | 41,828 |
| 2026-09 | 52,556 | 751 | 349 | 0.16 | 52,554 |
| 2026-10 | 35,074 | 244 | 52 | 0.13 | 35,052 |
| 2026-11 | 41,430 | 219 | 431 | 0.15 | 37,452 |
| 2026-12* | 28,578 | 122 | 185 | 0.10 | 27,811 |

```text
Requests per month (thousands)
2025-10 ██████████ 49      2026-06 ██████████▎ 51
2025-11 ██████████▎ 51     2026-07 ███████▌ 38
2025-12 ████████▌ 43       2026-08 ████████▍ 42
2026-01 ████████▌ 42       2026-09 ██████████▌ 53
2026-02 ██████▎ 31         2026-10 ███████ 35
2026-03 ██████▊ 34         2026-11 ████████▎ 41
2026-04 ██████ 30          2026-12* █████▊ 29 (13 days)
2026-05 █████████▍ 47
```

Largest days: 2026-06-05 (6,445), 2025-10-08 (5,695), 2026-08-31 (4,738), 2026-09-20 (3,979), 2026-08-30 (3,952).

### What the numbers show

- **Light, steady use.** About 30,000 to 52,000 requests a month, with no growth trend over 15 months.
- **The API count matches Neptune.** The Neptune reader's own rate, converted to a daily total, agrees with the API Gateway count within a fraction of a percent in almost every month. So essentially all SPARQL traffic arrives through `sparql.vanderbilt.edu`. The writer instance handled 38 requests in the whole window. The exception is November 2025, where Neptune shows 22,837 against 50,942 at the API. The reader's CPU peaked at 99.9% that month, so it may have been restarted or unresponsive. I did not confirm the cause.
- **Errors are low.** 4xx is about 0.9% and 5xx about 0.2% of requests in the 12 months. The 5xx counts cluster in October to December 2025 (727 across those three months) and September and November 2026 (349 and 431).
- **Slow responses.** Average latency is about 1.5 seconds, which is long for the small number of requests. I did not break it down by query.
- **CPU.** The reader averages about 7% to 11% CPU, but it hit 95% or more on 20 days of the 450, and 100% on some. A small instance (`db.t3.medium`, burstable) hitting its ceiling is consistent with heavy individual queries and with the slow average response time.
- **Monthly bytes are small** (0.1 to 0.3 GB), so the answers are small.

### Limitations

1. **Syriaca and SPEAR cannot be separated.** The endpoint has no request log, referrer, user agent, or query text, so I cannot say which site, page or person sent a request. CloudWatch only counts total requests.
2. **Other callers are included.** Any script, researcher, crawler, or test that calls the endpoint is counted. Without the user agent or IP I cannot say how many requests come from real visitors.
3. **Not bots versus humans.** The API has no WAF, so there is no bot labelling like on the Syriac Corpus distribution.
4. **Requests, not queries or visitors.** One page view on either site can issue several SPARQL requests, or none if the result was cached by the browser. If the sites call the endpoint from the browser, a person's activity could produce many requests.
5. **Estimate for Neptune.** The Neptune figures come from a per-second rate averaged per day, so they are approximate. API Gateway counts are exact.
6. **15-month limit.** CloudWatch metrics older than about 15 months no longer exist, and no logs exist for any earlier period.
7. **Only requests that reach the API.** Browser-cached results, or queries run directly inside the VPC (for example `neptune_loader`), do not appear in the API count. The Neptune reader count matching the API count suggests there is little direct use.
8. **Throttling is invisible.** The throttle of 10 requests per second would cause 429 responses, counted among the 4xx. I did not see evidence of heavy throttling, but the counts are too small to say.


