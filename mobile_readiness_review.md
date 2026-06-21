# GharSacho Mobile Readiness Review

This report analyzes existing endpoints for compatibility with mobile applications (Flutter, React Native, Native Android/iOS). It evaluates payload size, nesting depth, and general efficiency, outlining necessary optimizations.

---

## 1. Dashboard Endpoints Assessment
* **Landlord Dashboard**: `/api/v1/landlord/dashboard-stats`
* **Agent Dashboard**: `/api/v1/agents/dashboard-stats`
* **Admin Dashboard**: `/api/v1/admin/dashboard-stats`

### Analysis
* **Payload Size**: **Medium**. These endpoints return aggregated counts, monthly metrics, and a 6-month historical graph projection.
* **Nesting Level**: **Low-Medium**. Primarily objects containing scalar numbers, with an array of objects for graph representation.
* **Mobile Suitability**: **High**. No major changes needed for mobile devices. The payload size is well within limits (< 10KB) and can be rendered easily by charting engines in Flutter or React Native.
* **Optimization**: None needed immediately.

---

## 2. Heavy payload & Excessive Nesting Assessment

### A. Tenant Details Endpoint
* **Route**: `/api/v1/tenants/:id` (maps to `getTenantDetails` in `tenant.controller.ts`)

#### Analysis
* **Payload Size**: **Large**. It returns the tenant profile, unit details, property details, agent profiles, lease status, extension history, payment history (fully nested logs), and direct payment allocations.
* **Nesting Level**: **Very High**. Up to 5 layers deep:
  `Tenant -> unit -> property -> directPayments -> allocations -> paymentLog`
* **Mobile Suitability**: **Medium-Low**. A tenant with 2-3 years of monthly rent logs and payment receipts will generate a massive JSON payload (> 50KB). This is inefficient for cellular networks.
* **Optimization Recommendation**:
  * **Option 1 (Recommended)**: Paginate the `payments` and `directPayments` arrays within the tenant details, or fetch them lazily from a separate endpoint (`GET /api/v1/payments?tenantId=:id`) instead of nesting them fully.
  * **Option 2**: Expose a simplified view for the mobile profile screen, omitting billing allocations and historical receipts.

---

### B. Landlord Properties List
* **Route**: `/api/v1/properties` (maps to `getMyProperties` in `property.controller.ts`)

#### Analysis
* **Payload Size**: **Large**. Returns all properties with all units, nested leases, contracts, and assigned agents.
* **Nesting Level**: **High**. 3 layers deep:
  `Property -> units -> assignedAgent -> profile`
* **Mobile Suitability**: **Medium**. For small landlords with 1-2 properties, this is acceptable. For large landlords with 5+ properties and 50+ units, this payload grows exponentially.
* **Optimization Recommendation**:
  * **Mandatory Pagination**: Standardize pagination query arguments (`page`, `limit`) to restrict the number of properties loaded in one call.
  * **Selective Fields**: Introduce query filters like `?summary=true` to fetch property cards (name, location, total units count) instead of deep nesting every unit and agent profile.

---

### C. Landlord / Agent Tenants List
* **Route**: `/api/v1/landlord/tenants` (and `/api/v1/tenants`)

#### Analysis
* **Payload Size**: **Medium-Large**. Queries active leases, active contracts, and payments, calculating rents and pending dues on-the-fly for every tenant.
* **Nesting Level**: **Medium**. Maps elements to a flat array structure.
* **Mobile Suitability**: **Medium**. The flat structure is great, but calculating rent rules and aggregating payment logs for every single tenant on-the-fly inside the loop will cause CPU bottlenecks as the database grows.
* **Optimization Recommendation**:
  * **Mandatory Pagination**: Support `?page=1&limit=20` to only evaluate rent cycles and due amounts for the visible batch of tenants.
  * **Caching**: Cache calculated rent balances or persist them inside the database instead of re-computing for every GET list request.

---

## 3. Standardized Pagination Recommendation
Any list endpoint must support the standardized pagination schema:
`GET /api/v1/module?page=1&limit=20`

Response format:
```json
{
  "status": "success",
  "data": {
    "page": 1,
    "limit": 20,
    "total": 125,
    "totalPages": 7,
    "items": []
  }
}
```

This will be applied to:
* **Tenants**: `/api/v1/tenants` and `/api/v1/landlord/tenants`
* **Properties**: `/api/v1/properties`
* **Notifications**: `/api/v1/notifications/me`
* **Payments/Invoices**: `/api/v1/payments`
* **Contracts**: `/api/v1/contracts/landlords` and `/api/v1/contracts/agents`
* **Partnerships**: `/api/v1/partnerships/agents` and `/api/v1/partnerships/landlords`

---

## 4. Mobile File Upload Readiness (Multipart/Form-Data)
Mobile uploads differ from web uploads in terms of stream handling and boundary headers.
* **Current Middleware**: Multer `memoryStorage()` is used. This is fully compatible with mobile boundaries since the request is read into buffers.
* **MIME Verification Alert**: The backend strictly validates MIME types:
  ```typescript
  const ACCEPTED_AGREEMENT_MIME_TYPES = new Set(['application/pdf', 'image/jpeg', 'image/png']);
  ```
  Mobile developers **must** explicitly set `Content-Type` to `image/jpeg` or `application/pdf` in their multipart files payload. Standard mobile library defaults (like `application/octet-stream`) will fail MIME-type checks and result in `400 Bad Request`.
