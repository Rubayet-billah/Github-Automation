# Backend Image APIs Audit & Migration Plan

## Goal Description

The multi-publisher platform currently has several frontend workarounds to correct, prepend, or rewrite image URLs because the backend APIs return image data in inconsistent formats:

1. Some APIs return relative file paths (requiring the frontend to prepend `process.env.R2_PUBLIC_URL`).
2. Some APIs return hardcoded absolute URLs pointing to `https://images.datainsightsmarket.com/...` regardless of which publisher site is requesting the data, forcing the frontend to use `fixImageUrl()` in `MRFImage` to string-replace `datainsightsmarket.com` with the tenant's `websiteDomain` (e.g. `insightmarketdata.com`, `datainsightsreports.com`, `marketreportanalytics.com`).

This document provides a **complete list of backend APIs** that return images, details the exact transformations the frontend is currently performing, and outlines how the backend should be updated.

---

## User Review Required

> [!IMPORTANT]
> **Backend Multi-Tenant Image Strategy**:
> Since each publisher website runs on its own domain (e.g., `insightmarketdata.com`, `datainsightsreports.com`, `marketreportanalytics.com`), the backend must either:
>
> 1. **(Recommended)** Return full publisher-specific URLs dynamically using the publisher context/code (e.g. `https://images.<publisherDomain>/<path>`), **OR**
> 2. Consistently return standard relative paths (`/<path>`) without any domain across all endpoints, allowing the frontend to simply prepend `R2_PUBLIC_URL`.
>
> Eliminating hardcoded `images.datainsightsmarket.com` from the backend will allow us to completely remove fragile runtime string replacements (`url.replaceAll(...)`) in the frontend.

---

## Summary Matrix: All APIs Modifying Image URLs

| #     | Backend API Endpoint                                            | HTTP Method | Frontend Function / File                                                                                                                                                     | Image Field(s)                    | Current Backend Format                                                          | Frontend Action Currently Taken                                                      | Desired Backend Response                                                                 |
| ----- | --------------------------------------------------------------- | ----------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------- | ------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------- |
| **1** | `/api/v5/client-logo`                                           | `GET`       | `fetchSponsorLogos` & `fetchSponsorLogosClient` ([`fetchFunctions.js:81, 99`](file:///f:/Projects/Edge%20N%20Roots/publishers/utils/fetchFunctions.js#L81-L101))             | `image`, `image2`                 | Relative path (e.g. `client-logos/logo.png`) or `images.datainsightsmarket.com` | Prepends `${process.env.R2_PUBLIC_URL}/` to both `image` and `image2`                | Publisher-specific CDN URL: `https://images.<domain>/...` or standardized relative path  |
| **2** | `/api/v5/team`                                                  | `GET`       | `fetchTeamMembers` ([`fetchFunctions.js:18`](file:///f:/Projects/Edge%20N%20Roots/publishers/utils/fetchFunctions.js#L18))                                                   | `image`                           | Relative path (e.g. `team/member.jpg`)                                          | Prepends `${process.env.R2_PUBLIC_URL}/`                                             | Publisher-specific CDN URL: `https://images.<domain>/...`                                |
| **3** | `/api/v5/testimonial`                                           | `GET`       | `fetchTestimonials` ([`fetchFunctions.js:46`](file:///f:/Projects/Edge%20N%20Roots/publishers/utils/fetchFunctions.js#L46))                                                  | `image`                           | Relative path or hardcoded `images.datainsightsmarket.com`                      | Prepends `${process.env.R2_PUBLIC_URL}/` + replaced via `fixImageUrl`                | Publisher-specific CDN URL: `https://images.<domain>/...`                                |
| **4** | `/api/v5/author`                                                | `GET`       | `fetchAuthor` ([`fetchFunctions.js:270`](file:///f:/Projects/Edge%20N%20Roots/publishers/utils/fetchFunctions.js#L270))                                                      | `profilePicture`                  | Relative path (e.g. `authors/avatar.jpg`)                                       | Prepends `${process.env.R2_PUBLIC_URL}/`                                             | Publisher-specific CDN URL: `https://images.<domain>/...`                                |
| **5** | `/api/v5/report/${slug}`                                        | `GET`       | `fetchReportData` & [`RDContentRenderer.js:304`](file:///f:/Projects/Edge%20N%20Roots/publishers/components/report/components/RDContentRenderer.js#L304)                     | `images[].url`, `images[].banner` | Relative path or hardcoded URL                                                  | Prepends `process.env.R2_PUBLIC_URL + "/" + report.images[0].url` for primary banner | Publisher-specific CDN URL: `https://images.<domain>/<pubCode>/images/<locale>/<id>.png` |
| **6** | Report Charts in `rd.chart` / Cloudflare content                | `GET`       | `RDChartContainer.js` ([`RDChartContainer.js:30`](file:///f:/Projects/Edge%20N%20Roots/publishers/components/report/components/charts/RDChartContainer.js#L30))              | `chartImage.url`                  | Hardcoded `https://images.datainsightsmarket.com/...`                           | Replaced dynamically at runtime via `MRFImage` / `fixImageUrl`                       | Dynamic publisher domain: `https://images.<domain>/...`                                  |
| **7** | `/api/pr` & `/api/pr/${id}`                                     | `GET`       | `fetchAllPR` & `fetchPRDetail` ([`NewsCard.js`](file:///f:/Projects/Edge%20N%20Roots/publishers/components/pressRelease/components/NewsCard.js))                             | `image`, `category.banner`        | Hardcoded `images.datainsightsmarket.com` or relative path                      | Handled through `MRFImage` which calls `fixImageUrl()`                               | Publisher-specific CDN URL: `https://images.<domain>/...`                                |
| **8** | `/api/company/profile` & `/api/company/profile/${symbol}`       | `GET`       | `fetchCompanies` & `fetchCompanyDetail` ([`CompanyLogo.js`](file:///f:/Projects/Edge%20N%20Roots/publishers/components/companies/relatedCompanies/CompanyLogo.js))           | `company.image`                   | External (FMP) or `images.datainsightsmarket.com`                               | Replaced at runtime in `MRFImage` via `fixImageUrl`                                  | Retain valid third-party CDN or publisher R2 URL                                         |
| **9** | `/api/case-studies` & `/api/case-studies/${id}` (where enabled) | `GET`       | `fetchCaseStudies` & `fetchCaseStudyDetail` ([`CaseStudyDetailPage`](file:///f:/Projects/Edge%20N%20Roots/publishers/app/%5Blocale%5D/case-studies/%5Bslug%5D/page.js#L223)) | `image`, `author.profilePicture`  | Hardcoded `images.datainsightsmarket.com`                                       | Handled through `MRFImage` / `fixImageUrl`                                           | Dynamic publisher domain: `https://images.<domain>/...`                                  |

---

## Detailed Breakdown of Frontend Actions & Backend Requirements

### 1. Sponsor / Client Logos (`/api/v5/client-logo`)

- **Backend Endpoint**: `GET /api/v5/client-logo` (and server proxy `app/api/logo/route.js`)
- **Affected Fields**: `image`, `image2`
- **Current Frontend Action** ([`fetchFunctions.js:97-101`](file:///f:/Projects/Edge%20N%20Roots/publishers/utils/fetchFunctions.js#L97-L101)):
  ```javascript
  const newData = data.map((cl) => ({
    ...cl,
    image: `${process.env.R2_PUBLIC_URL}/${cl?.image}`,
    image2: `${process.env.R2_PUBLIC_URL}/${cl?.image2}`,
  }));
  ```
- **Backend Fix Needed**: Return the fully qualified URL matching the tenant (`https://images.<publisher-domain>/...`) or ensure `cl.image` does not contain `datainsightsmarket.com`.

---

### 2. Team Members (`/api/v5/team`)

- **Backend Endpoint**: `GET /api/v5/team`
- **Affected Field**: `image`
- **Current Frontend Action** ([`fetchFunctions.js:18`](file:///f:/Projects/Edge%20N%20Roots/publishers/utils/fetchFunctions.js#L18)):
  ```javascript
  const newData = data.map((tm) => ({
    ...tm,
    image: `${process.env.R2_PUBLIC_URL}/${tm?.image}`,
  }));
  ```
- **Backend Fix Needed**: Provide full URL with the active publisher's image domain or a clean relative path.

---

### 3. Testimonials (`/api/v5/testimonial`)

- **Backend Endpoint**: `GET /api/v5/testimonial?local=...`
- **Affected Field**: `image` (avatar/client logo)
- **Current Frontend Action** ([`fetchFunctions.js:46`](file:///f:/Projects/Edge%20N%20Roots/publishers/utils/fetchFunctions.js#L46)):
  ```javascript
  const newData = data.map((ts) => ({
    ...ts,
    image: `${process.env.R2_PUBLIC_URL}/${ts?.image}`,
  }));
  ```
- **Backend Fix Needed**: Return the correct tenant domain rather than `images.datainsightsmarket.com`.

---

### 4. Author Details (`/api/v5/author`)

- **Backend Endpoint**: `GET /api/v5/author?authorId=...&local=...`
- **Affected Field**: `profilePicture`
- **Current Frontend Action** ([`fetchFunctions.js:270`](file:///f:/Projects/Edge%20N%20Roots/publishers/utils/fetchFunctions.js#L270)):
  ```javascript
  const newData = {
    ...data,
    profilePicture: `${process.env.R2_PUBLIC_URL}/${data?.profilePicture}`,
  };
  ```
- **Backend Fix Needed**: Return `profilePicture` with the correct publisher CDN domain.

---

### 5. Report Detail Images (`/api/v5/report/${slug}`)

- **Backend Endpoint**: `GET /api/v5/report/${slug}?local=...`
- **Affected Fields**: `report.images` array (`url`, `banner`, `type`)
- **Current Frontend Actions**:
  1. **Banner Image** ([`RDContentRenderer.js:304`](file:///f:/Projects/Edge%20N%20Roots/publishers/components/report/components/RDContentRenderer.js#L304)):
     ```javascript
     const bannerImageUrl =
       report?.images?.[0]?.type === "primary"
         ? process.env.R2_PUBLIC_URL + "/" + report.images[0].url
         : "";
     ```
  2. **OpenGraph Meta Tags** ([`app/[locale]/reports/[slug]/page.js:52`](file:///f:/Projects/Edge%20N%20Roots/publishers/app/%5Blocale%5D/reports/%5Bslug%5D/page.js#L52)):
     ```javascript
     openGraph: {
       images: report.images?.map(
         (i) => `https://images.${websiteDomain}/` + i.url,
       ) || [];
     }
     ```
  3. **JSON-LD Dataset Schema** ([`RDContentRenderer.js:245-248`](file:///f:/Projects/Edge%20N%20Roots/publishers/components/report/components/RDContentRenderer.js#L245-L248)):
     ```javascript
     url: img.url?.startsWith("http")
       ? img.url
       : `https://images.${websiteDomain}/${img.url?.replace(/^\//, "")}`;
     ```
- **Backend Fix Needed**:
  In the report object, return `images[].url` pre-formatted with the tenant's domain:
  `https://images.<publisher-domain>/<pubCode>/images/<locale>/<id>.png` instead of `https://images.datainsightsmarket.com/...` or un-prefixed relative strings.

---

### 6. The `fixImageUrl` Runtime Catch-All ([`utils/imageHelper.js`](file:///f:/Projects/Edge%20N%20Roots/publishers/utils/imageHelper.js))

Whenever an image URL is rendered via `<MRFImage />`, it runs:

```javascript
export const fixImageUrl = (url) => {
  if (!url || typeof url !== "string") return url;
  if (url.includes("https://images.datainsightsmarket.com")) {
    return url.replaceAll("datainsightsmarket.com", getTargetDomain());
  }
  return url;
};
```

This is currently used in **16+ components**:

- Testimonial cards (`Testimonials.js`, `TestimonialCard.js`, `TestimonialListingCard.js`)
- News & Press Release cards (`NewsCard.js`, `SidebarNewsCard.js`, `StarNewsCard.js`)
- Report charts (`RDChartContainer.js`)
- Team cards (`TeamCard.js`)
- Sponsor cards (`SponsordCard.js`)
- Company logos (`CompanyLogo.js`)
- Case study detail & cards

**Why this is problematic**:
If the backend returns hardcoded `images.datainsightsmarket.com`, any external consumer (like RSS feeds, Google crawlers, social share bots, schema scrapers) that does not pass through `<MRFImage />` will receive the wrong publisher domain.

---

## Action Plan for Backend Team

```mermaid
flowchart TD
    Req["Incoming API Request to Backend"]
    Identify["Identify Publisher (from Header, Host, or Publisher Code param)"]
    Resolve["Resolve Publisher Image CDN: images.{websiteDomain}"]

    Req --> Identify --> Resolve

    Resolve --> Logo["/api/v5/client-logo: return full image & image2 URLs"]
    Resolve --> Team["/api/v5/team: return full image URL"]
    Resolve --> Testimonial["/api/v5/testimonial: return full image URL"]
    Resolve --> Author["/api/v5/author: return full profilePicture URL"]
    Resolve --> Report["/api/v5/report/{slug}: return full images[].url with correct domain"]
    Resolve --> PR["/api/pr: return full banner and image URLs"]
```

### Steps for Backend Update:

1. **Add Publisher Domain Mapping in Backend**:
   - Associate each publisher code with its respective image host:
     - `IMD` &rarr; `images.insightmarketdata.com`
     - `DIR` &rarr; `images.datainsightsreports.com`
     - `MRA` &rarr; `images.marketreportanalytics.com`
     - `DIM` &rarr; `images.datainsightsmarket.com`
2. **Update v5 Response Serializers**:
   - Update `/api/v5/client-logo`, `/api/v5/team`, `/api/v5/testimonial`, `/api/v5/author`, and `/api/v5/report` to output the domain dynamically based on the publisher context.
3. **Frontend Cleanup Once Backend is Deployed**:
   - Once backend returns fully qualified URLs, remove the `.map(cl => ({ ... image: ... }))` manual transformations in `utils/fetchFunctions.js`.
   - Remove `url.replaceAll("datainsightsmarket.com", ...)` in `utils/imageHelper.js`.
