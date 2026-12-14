# Gaddel site usage: CloudFront requests, 14 days

Window: 2026-11-30 to 2026-12-14 (14 days, UTC). Retrieved 2026-12-14.
Account: 385982638687 (AWS profile `cas-dhc`), region us-east-1.

## Requests by site

| Site | Domains on the distribution | CloudFront ID | Requests (14 d) | Share | Avg per day |
|---|---|---|---:|---:|---:|
| Syriaca.org | syriaca.org, www.syriaca.org, dev.syriaca.org | E39SYIEQIENS8U | 2,304,959 | 45.0% | 164,640 |
| Syriac Corpus | syriaccorpus.org, dev.syriaccorpus.org | E2EEETHBW0A4TB | 1,211,297 | 23.7% | 86,521 |
| British Library (Syriac) | bl.syriac.uk, dev-bl.syriac.uk | EVTI8USWUK87Y | 503,252 | 9.8% | 35,947 |
| GEDSH | gedsh.bethmardutho.org | E2SKN9GUI0VAVF | 453,849 | 8.9% | 32,418 |
| Caesarea Maritima | caesarea-maritima.org | E1MGY3FV31OZQ1 | 268,898 | 5.3% | 19,207 |
| Hugoye | hugoye.bethmardutho.org | E1XZDXIRZ5944N | 199,117 | 3.9% | 14,223 |
| SPEAR (Spear-Prosop) | spear-prosop.org, dev.spear-prosop.org | E254E89G1FZS03 | 178,574 | 3.5% | 12,755 |
| Gaddel Translations | gaddel-translations.vanderbilt-digital-lab.io | E1HVBPZZU7VVGQ | 542 | 0.01% | 39 |
| Architectura Sinica (new site) | architecturasinica.vanderbilt-digital-lab.io | E3DXER72Y00H9P | 1 | <0.01% | 0 |
| **Total** | | | **5,120,489** | 100% | 365,749 |

```text
Syriaca.org        ████████████████████████████████████████████ 2,304,959
Syriac Corpus      ███████████████████████▌                     1,211,297
British Library    █████████▊                                     503,252
GEDSH              ████████▉                                      453,849
Caesarea Maritima  █████▎                                         268,898
Hugoye             ███▉                                           199,117
SPEAR              ███▌                                           178,574
Translations       ▏                                                  542
Architectura Sinica ▏                                                   1
```

```mermaid
xychart-beta
    title "CloudFront requests per site, 14 days (thousands)"
    x-axis ["Syriaca", "Corpus", "BL", "GEDSH", "Caesarea", "Hugoye", "SPEAR"]
    y-axis "Requests (thousands)" 0 --> 2500
    bar [2305, 1211, 503, 454, 269, 199, 179]
```

Translations (542) and Architectura Sinica (1) are left off the Mermaid chart because they are too small to see.

## Source of the data

- **Metric:** the CloudWatch metric `Requests` in the `AWS/CloudFront` namespace, statistic `Sum`, dimensions `DistributionId` and `Region=Global`.
- **How it was pulled:** one `aws cloudwatch get-metric-statistics` call per distribution, with a single 14-day period (1,209,600 seconds) ending at the time of retrieval.
- **Which sites:** the 9 CloudFront distributions that serve Gaddel static sites. A tenth distribution (`playnicely-videos`) belongs to another project and is excluded.
- **Cost and setup:** these metrics are free and on by default. No logging had to be enabled to get them.
- **Site names:** taken from the CloudFront aliases and S3 origin names (`srophe-syriaca-front-end`, `gaddel-syriaccorpus-site`, and so on). The mapping of distribution to site is my reading of those names.

## What the numbers mean

A "request" is one HTTP request that reached CloudFront. That includes HTML pages, JSON data files, JavaScript, CSS, images and fonts. One person opening one page typically produces many requests. A search done in the browser against JSON files also produces requests, one per JSON file fetched.

These figures show relative load. They are **not** page views, visits or unique users.

## Limitations

1. **Requests are not visits.** There is no breakdown by page, record or visitor. A single page view can generate dozens of asset requests, and the ratio differs by site. Comparing sites by request count favors sites with heavier pages or more JSON files per search.
2. **Bots are included.** Crawlers, scrapers and monitoring all count. A sampled syriaccorpus WAF log entry shows the bot-control rule `TGT_TokenAbsent` matching (in count mode), which means the request carried no bot-control token, as a script would not. I did not measure the bot share. The share of human traffic is unknown. Traffic from AI and search crawlers can be large for sites with many record pages.
3. **Cache behavior is not separated.** Requests served from the CloudFront cache and requests that reached S3 are counted together. Blocked requests (WAF) are counted as requests too.
4. **Single 14-day total.** There is no daily or weekly trend in this table. A single busy day, a crawler burst, or a deploy with cache invalidation can skew it. The sites may have seasonal use (term time, conferences).
5. **No geography, referrers, devices or time of day.** CloudWatch metrics do not include them. As of today none of the 10 distributions has access logging, so these cannot be reconstructed for any past period.
6. **Search usage is invisible in this data.** Most searching is done client side against JSON files, not through the API and OpenSearch. That has two consequences:
   - Search queries and filters never reach AWS, so they are in no log. Only client-side analytics can record them. The Lambda logging suggested earlier would capture only the small amount of API-based search (Hugoye, British Library, Syriaca letter browse), so it is of limited value.
   - CloudFront access logs will show which JSON files are fetched, which gives a rough signal of search activity (for example, a request for a large index file), but not what was searched for.
7. **Sites served from two places.** Several of these domains (syriaca.org, syriaccorpus.org, caesarea-maritima.org, gedsh.bethmardutho.org, bl.syriac.uk, spear-prosop.org) also appear in the legacy ALB listener rules (ECS Srophe apps). I did not check DNS. The ALB metrics (see the legacy sites section) show no traffic for Syriaca, Caesarea and SPEAR, so the table above is complete for them. Syriac Corpus, British Library and GEDSH moved from the ALB to CloudFront during Oct to Nov 2026, so older ALB history for them is separate.
8. **Dev domains are mixed in.** `dev.*` aliases share a distribution with production, so developer and test traffic is included and cannot be separated without access logs.
9. **Low-traffic distributions.** The 542 and 1 request figures for Translations and Architectura Sinica are on their `vanderbilt-digital-lab.io` domains. The real Architectura Sinica site (`architecturasinica.org`) is not on CloudFront in this account, so the "1" does not describe its usage.
10. **Metric timing.** CloudWatch may lag by several minutes. The last few minutes before retrieval may be missing.
11. **Retention.** CloudWatch keeps 1-hour data points for 15 months, but only this one 14-day total was pulled.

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

### Syriac Corpus, last 14 days (CloudWatch Logs Insights on `aws-waf-logs-CloudFrontDistribution-E2EEETHBW0A4TB`)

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


## Legacy sites (ECS behind the Divinity-Srophe-ALB)

### Source

- **Metrics:** CloudWatch namespace `AWS/ApplicationELB`, load balancer `app/Divinity-Srophe-ALB/aeeba3de78184294`. `RequestCount` was read per target group, with a 1-day period for 450 days (`legacy-usage-daily.csv`). Response-code counts (`HTTPCode_Target_*`, `HTTPCode_ELB_*`), `ProcessedBytes` and `NewConnectionCount` were read for the 14 days from 2026-11-30.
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

### Requests per target group, last 14 days (2026-11-30 to 2026-12-13)

Two measures are shown. `RequestCount` is requests the ALB routed to a target group. "Answered by app" is the number of responses the application itself returned (2xx, 3xx, 4xx, 5xx from targets).

| Site | RequestCount | Share | Answered by app | Share |
|---|---:|---:|---:|---:|
| Logar Andes | 12,892,652 | 53.1% | 2,891,248 | 52.2% |
| Architectura Sinica (dev) | 8,506,397 | 35.0% | 196,147 | 3.5% |
| Architectura Sinica (prod) | 1,558,324 | 6.4% | 1,532,064 | 27.7% |
| Beth Qatraye | 1,317,384 | 5.4% | 916,488 | 16.6% |
| **Total** | **24,274,757** | 100% | **5,535,947** | 100% |

```text
RequestCount (millions)         Answered by app (millions)
Logar        ████████████ 12.9   ███████████████████████████ 2.89
ArchSin dev  ████████ 8.5        ██ 0.20
ArchSin prod █▌ 1.6              ██████████████▌ 1.53
Beth Qatraye █▎ 1.3              ████████▌ 0.92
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

### Findings

- **Most ALB requests never reach the application.** Over 14 days the ALB handled about 25.0M requests, but the targets answered only 5.5M (2xx 5,354,231; 3xx 15,802; 4xx 151,969; 5xx 13,945). The ALB itself generated 19,235,358 4XX and 534,760 5XX responses (about 77% of requests). Typical causes are malformed requests, blocked or rejected requests, and clients that close the connection early (status 460). The metric does not say which, and without ALB access logs the cause cannot be found. `NewConnectionCount` was 48.1M, about two connections per request, which fits scanners or clients that open and abandon connections.
- **Architectura Sinica (dev) is the clearest case.** It received 8.5M requests in 14 days but only 196,147 were answered by the app. Its traffic is almost entirely unanswered requests, so it should not be read as usage.
- **Application-answered requests are the better usage measure.** On that basis Logar Andes is largest (2.9M), then Architectura Sinica prod (1.5M), then Beth Qatraye (0.9M). Even these include bots.
- **WAF (`Srophe-ALB-WAF`):** 14-day totals are 25,749,088 allowed and 208,880 blocked. Blocks came from Bot Control (114,859) and the IP reputation list (94,021). The rate-limit rule blocked nothing. That ACL's Bot Control counts are not itemized by bot type, because the ACL has no log destination, so the bot analysis done for Syriac Corpus cannot be repeated here.
- **Server errors:** the app returned 5XX on Architectura Sinica prod (6,227) and Beth Qatraye (7,656) in 14 days. This is small relative to answered requests (0.4% and 0.8%).
- **Volume bursts:** the ALB peaked at 71.3M in August 2026, mainly from Architectura Sinica prod (28.9M) and Corpus (11.4M), then 43.7M in October driven by Logar (29.5M). 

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
- The share of requests the app answers varies by site and over time, so a high routed count does not mean high usage. In the 14-day window above, Architectura Sinica dev answered only 3.5% of its requests.
- These counts include bots, and the Beth Qatraye dip in September 2026 (0.6M) is unexplained.
- Anything older than about 15 months is no longer in CloudWatch. Per-page, country and visitor detail does not exist for any period, because the ALB has no access logs.

### Limitations specific to the legacy sites

1. **No visit, page, host or country data.** CloudWatch counts requests per target group only. Several host names share one group.
2. **Two pulls differ slightly.** The 14-day total from daily periods (24,274,757) and the single 14-day period (25,047,321) differ by about 3%, because CloudWatch aligns the two windows differently. Use the daily-period numbers for per-site comparisons.
3. **Dev and test hosts are included** where they share a target group (`test.architecturasinica.org` is in the production group).
4. **ECS container logs not analyzed.** CloudWatch log groups exist for the three ECS apps (`ecs/SropheLogar`, `ecs/SropheTcadrt`, `ecs/DevTcadrt`, `ecs/SropheBethqatraye`, 1 to 7 days retention). I did not open them. They are application logs and probably do not hold per-request data, and with 1 to 7 days of retention they would add little history.
5. **Bots and the cause of the unanswered requests are unknown** until ALB access logs are enabled.
