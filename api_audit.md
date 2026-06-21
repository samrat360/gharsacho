# GharSacho API Audit

This document lists all active endpoints grouped by module, detailing their paths, HTTP methods, authorization requirements, payloads, and response structures to guide mobile app integration.

---

## 1. Authentication Module
* **Base Path**: `/api/v1/auth`

### signup
* **Route**: `/api/v1/auth/signup`
* **Method**: `POST`
* **Authentication**: None
* **Request Body**:
  ```json
  {
    "email": "user@example.com",
    "password": "Password123!",
    "fullName": "John Doe",
    "username": "johndoe",
    "phoneNumber": "9876543210",
    "address": "Kathmandu, Nepal",
    "role": "LANDLORD" // Or "AGENT"
  }
  ```
* **Response Body (Success)**:
  ```json
  {
    "status": "success",
    "message": "Account registered successfully.",
    "data": {
      "userId": "uuid-string",
      "email": "user@example.com",
      "role": "LANDLORD"
    }
  }
  ```
* **Error Responses**:
  * `400 Bad Request`: Email/username already taken, or validation failed.

### login
* **Route**: `/api/v1/auth/login`
* **Method**: `POST`
* **Authentication**: None (Rate limited: `authLoginLimiter`)
* **Request Body**:
  ```json
  {
    "identifier": "user@example.com", // email, username, or phone
    "password": "Password123!"
  }
  ```
* **Response Body (Success)**:
  ```json
  {
    "status": "success",
    "message": "Login successful.",
    "data": {
      "token": "accessTokenString",
      "refreshToken": "refreshTokenString",
      "user": {
        "id": "uuid-string",
        "email": "user@example.com",
        "role": "LANDLORD",
        "isActive": true,
        "createdAt": "2026-06-17T05:00:00.000Z",
        "profile": { ... },
        "activeSubscription": { ... }
      }
    }
  }
  ```
* **Error Responses**:
  * `401 Unauthorized`: Invalid credentials.
  * `403 Forbidden`: Deactivated or unverified account.

### getMe
* **Route**: `/api/v1/auth/me`
* **Method**: `GET`
* **Authentication**: Bearer Token (Access Token)
* **Response Body (Success)**:
  ```json
  {
    "status": "success",
    "data": {
      "user": {
        "id": "uuid-string",
        "email": "user@example.com",
        "role": "LANDLORD",
        "isActive": true,
        "createdAt": "...",
        "profile": { ... },
        "activeSubscription": { ... }
      }
    }
  }
  ```

### requestPasswordResetOtp
* **Route**: `/api/v1/auth/forgot-password/request-otp`
* **Method**: `POST`
* **Authentication**: None
* **Request Body**:
  ```json
  {
    "email": "user@example.com",
    "role": "LANDLORD"
  }
  ```
* **Response Body (Success)**:
  ```json
  {
    "status": "success",
    "message": "OTP has been sent to your email."
  }
  ```

### verifyPasswordResetOtp
* **Route**: `/api/v1/auth/forgot-password/verify-otp`
* **Method**: `POST`
* **Authentication**: None
* **Request Body**:
  ```json
  {
    "email": "user@example.com",
    "otp": "123456"
  }
  ```
* **Response Body (Success)**:
  ```json
  {
    "status": "success",
    "message": "OTP verified successfully."
  }
  ```

### resetPasswordWithOtp
* **Route**: `/api/v1/auth/forgot-password/reset`
* **Method**: `POST`
* **Authentication**: None
* **Request Body**:
  ```json
  {
    "email": "user@example.com",
    "role": "LANDLORD",
    "newPassword": "NewPassword123!",
    "confirmPassword": "NewPassword123!"
  }
  ```
* **Response Body (Success)**:
  ```json
  {
    "status": "success",
    "message": "Password reset successfully."
  }
  ```

---

## 2. Landlords Module
* **Base Path**: `/api/v1/landlord`

### getDashboardStats
* **Route**: `/api/v1/landlord/dashboard-stats`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)
* **Response Body (Success)**:
  ```json
  {
    "status": "success",
    "data": {
      "stats": {
        "totalProperties": 5,
        "totalUnits": 12,
        "activeTenants": 8,
        "collectedIncome": 150000,
        "pendingDues": 35000,
        "incomingPartnerships": 2,
        "pendingContracts": 1,
        "occupiedUnits": 8
      },
      "graphData": [
        { "name": "Jan", "income": 120000, "dues": 10000 },
        { "name": "Feb", "income": 130000, "dues": 8000 }
        // ...
      ]
    }
  }
  ```

### getLandlordTenants
* **Route**: `/api/v1/landlord/tenants`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)
* **Response Body (Success)**:
  * Returns list of tenants from both active leases and verified contracts.
  * *Supports pagination, sorting, search.*

### changeLandlordPassword
* **Route**: `/api/v1/landlord/change-password`
* **Method**: `PATCH`
* **Authentication**: Access Token (LANDLORD only)
* **Request Body**:
  ```json
  {
    "oldPassword": "OldPassword123!",
    "newPassword": "NewPassword123!",
    "confirmPassword": "NewPassword123!"
  }
  ```
* **Response Body (Success)**:
  ```json
  {
    "status": "success",
    "message": "Password changed successfully."
  }
  ```

### updateLandlordProfile
* **Route**: `/api/v1/landlord/profile`
* **Method**: `PUT`
* **Authentication**: Access Token (LANDLORD only)
* **Request Body**:
  ```json
  {
    "fullName": "Jane Doe",
    "email": "jane@example.com",
    "phoneNumber": "9812345678",
    "address": "Lalitpur, Nepal"
  }
  ```
* **Response Body (Success)**:
  ```json
  {
    "status": "success",
    "message": "Profile updated successfully."
  }
  ```

### updateLandlordBanking
* **Route**: `/api/v1/landlord/banking`
* **Method**: `PUT`
* **Authentication**: Access Token (LANDLORD only)
* **File Upload**: `mobileQr` (single image, multipart/form-data)
* **Request Body**:
  ```txt
  bankName: "Nabil Bank"
  bankAccountNo: "1234567890"
  bankAccountName: "Jane Doe"
  ```
* **Response Body (Success)**:
  ```json
  {
    "status": "success",
    "message": "Banking details updated successfully.",
    "data": {
      "mobileQrUrl": "landlord_qr_uuid_filename.png"
    }
  }
  ```

### deleteLandlordAccount
* **Route**: `/api/v1/landlord/delete-account`
* **Method**: `POST`
* **Authentication**: Access Token (LANDLORD only)
* **Request Body**:
  ```json
  {
    "password": "Password123!"
  }
  ```
* **Response Body (Success)**:
  ```json
  {
    "status": "success",
    "message": "Account deactivated successfully."
  }
  ```

---

## 3. Agents Module
* **Base Path**: `/api/v1/agents`

### getAgents
* **Route**: `/api/v1/agents`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD or ADMIN only)
* **Response Body (Success)**:
  * Returns a list of active agents for rental unit assignment.

### getDashboardStats (Agent)
* **Route**: `/api/v1/agents/dashboard-stats`
* **Method**: `GET`
* **Authentication**: Access Token (AGENT only)
* **Response Body (Success)**:
  * Returns commission statistics, linked landlord partners, managed tenants, and graph data.

### getAssignedLandlords
* **Route**: `/api/v1/agents/assigned-landlords`
* **Method**: `GET`
* **Authentication**: Access Token (AGENT only)
* **Response Body (Success)**:
  * Returns all landlords whose properties have units assigned to this agent.

### getAgentRequests
* **Route**: `/api/v1/agents/requests`
* **Method**: `GET`
* **Authentication**: Access Token (AGENT only)
* **Response Body (Success)**:
  * Returns commission payouts and deal requests.

### getAgentNotifications
* **Route**: `/api/v1/agents/notifications`
* **Method**: `GET`
* **Authentication**: Access Token (AGENT only)
* **Response Body (Success)**:
  * Returns notifications specific to the agent.

### toggleNotificationRead
* **Route**: `/api/v1/agents/notifications/:id/toggle-read`
* **Method**: `PATCH`
* **Authentication**: Access Token (AGENT only)
* **Response Body (Success)**:
  ```json
  {
    "status": "success",
    "data": {
      "isRead": true
    }
  }
  ```

### markAllNotificationsRead (Agent)
* **Route**: `/api/v1/agents/notifications/mark-all-read`
* **Method**: `PATCH`
* **Authentication**: Access Token (AGENT only)

### deleteNotification (Agent)
* **Route**: `/api/v1/agents/notifications/:id`
* **Method**: `DELETE`
* **Authentication**: Access Token (AGENT only)

### updateAgentProfile
* **Route**: `/api/v1/agents/profile`
* **Method**: `PUT`
* **Authentication**: Access Token (AGENT only)

### updateAgentBanking
* **Route**: `/api/v1/agents/banking`
* **Method**: `PUT`
* **Authentication**: Access Token (AGENT only)
* **File Upload**: `mobileQr` (single image)

### changeAgentPassword
* **Route**: `/api/v1/agents/change-password`
* **Method**: `PUT`
* **Authentication**: Access Token (AGENT only)

### deleteAgentAccount
* **Route**: `/api/v1/agents/delete-account`
* **Method**: `POST`
* **Authentication**: Access Token (AGENT only)

---

## 4. Properties Module
* **Base Path**: `/api/v1/properties`

### createProperty
* **Route**: `/api/v1/properties`
* **Method**: `POST`
* **Authentication**: Access Token (LANDLORD only)
* **Request Body**:
  ```json
  {
    "name": "Shanti Niwas",
    "location": "Patan, Lalitpur",
    "description": "Premium apartment building",
    "unitType": "APARTMENTAL",
    "rentDueDateType": "AD",
    "rentDueDay": 5,
    "vatEnabled": true,
    "vatRate": 13,
    "vatTreatment": "EXCLUSIVE",
    "units": [
      { "unitNumber": "A1", "areaSqFt": 750, "floor": "1st", "unitDetails": {} }
    ]
  }
  ```

### getMyProperties
* **Route**: `/api/v1/properties`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)
* **Response Body (Success)**:
  * Returns list of landlord properties.
  * *Supports pagination, sorting, search.*

### getPropertyById
* **Route**: `/api/v1/properties/:id`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)

### updateProperty
* **Route**: `/api/v1/properties/:id`
* **Method**: `PATCH`
* **Authentication**: Access Token (LANDLORD only)

### deleteProperty
* **Route**: `/api/v1/properties/:id`
* **Method**: `DELETE`
* **Authentication**: Access Token (LANDLORD only)

### assignAgentToUnit
* **Route**: `/api/v1/properties/units/:unitId/assign-agent`
* **Method**: `PATCH`
* **Authentication**: Access Token (LANDLORD only)
* **Request Body**:
  ```json
  {
    "agentId": "agent-uuid-string"
  }
  ```

---

## 5. Tenants Module
* **Base Path**: `/api/v1/tenants`

### getPublicTenantProfile
* **Route**: `/api/v1/tenants/public/:token`
* **Method**: `GET`
* **Authentication**: None (Rate limited: `publicEndpointLimiter`)
* **Response Body (Success)**:
  * Returns profile, lease agreement terms, and transaction list for rent sharing purposes.

### getLandlordTenants
* **Route**: `/api/v1/tenants`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)
* **Response Body (Success)**:
  * Returns list of active tenants under landlord's properties.
  * *Supports pagination, sorting, search.*

### registerTenantWithLease
* **Route**: `/api/v1/tenants`
* **Method**: `POST`
* **Authentication**: Access Token (LANDLORD only)
* **File Upload**: `agreementFile` (single PDF/image), `identificationFile` (single PDF/image)
* **Request Body**:
  * Multipart fields: `fullName`, `email`, `phoneNumber`, `permanentAddress`, `unitId`, `leaseStart`, `leaseEnd`, `rentCycle`, `grossMonthlyRent`, `deposit`, `yearlyIncrementPercent`, `rentDueDateType`, `rentDueDay`

### getAvailableUnits
* **Route**: `/api/v1/tenants/available-units`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)

### regenerateSharingToken
* **Route**: `/api/v1/tenants/:id/share-token`
* **Method**: `POST`
* **Authentication**: Access Token (LANDLORD only)

### getTenantDetails
* **Route**: `/api/v1/tenants/:id`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)

### removeTenant
* **Route**: `/api/v1/tenants/:id`
* **Method**: `DELETE`
* **Authentication**: Access Token (LANDLORD only)

---

## 6. Billing & Payments Module
* **Base Path**: `/api/v1/payments`

### getPublicPaymentReceipt
* **Route**: `/api/v1/payments/public/:id`
* **Method**: `GET`
* **Authentication**: None
* **Response Body (Success)**:
  * Returns the invoice detail, landlord bank QR, and other outstanding invoices for payment.

### submitPaymentProof
* **Route**: `/api/v1/payments/public/:id/submit-proof`
* **Method**: `POST`
* **Authentication**: None
* **File Upload**: `receipt` (single image, multipart/form-data)
* **Request Body**:
  * `paymentMethod`, `remarks`

### getLandlordPayments
* **Route**: `/api/v1/payments`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)
* **Response Body (Success)**:
  * Returns list of payment logs / invoices.
  * *Supports pagination, sorting, search, filtering by tenant, property, date.*

### createTenantBill
* **Route**: `/api/v1/payments`
* **Method**: `POST`
* **Authentication**: Access Token (LANDLORD only)

### recordDirectPayment
* **Route**: `/api/v1/payments/direct`
* **Method**: `POST`
* **Authentication**: Access Token (LANDLORD only)
* **File Upload**: `receipt` (single image)
* **Request Body**:
  * `tenantId`, `receivedAmount`, `paymentMethod`, `paymentDate`, `remarks`, `allocationMode` ("AUTO" or "MANUAL"), `selectedInvoiceIds` (JSON array of strings)

### getTenantUnpaidInvoices
* **Route**: `/api/v1/payments/unpaid/:tenantId`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)

### getTenantArrears
* **Route**: `/api/v1/payments/arrears/:tenantId`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)

### createMultiMonthBill
* **Route**: `/api/v1/payments/multi-month`
* **Method**: `POST`
* **Authentication**: Access Token (LANDLORD only)

### generateTenantPaymentSchedule
* **Route**: `/api/v1/payments/schedule/generate`
* **Method**: `POST`
* **Authentication**: Access Token (LANDLORD only)

### getTenantDueSchedule
* **Route**: `/api/v1/payments/schedule/:tenantId`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)

### bulkUploadPayments
* **Route**: `/api/v1/payments/bulk-upload`
* **Method**: `POST`
* **Authentication**: Access Token (LANDLORD only)

### getPaymentReceipt
* **Route**: `/api/v1/payments/:id`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)

### updatePaymentStatus
* **Route**: `/api/v1/payments/:id`
* **Method**: `PATCH`
* **Authentication**: Access Token (LANDLORD only)
* **Request Body**:
  ```json
  {
    "status": "VERIFIED" // Or "REJECTED", "PENDING"
  }
  ```

---

## 7. Lease Contracts Module
* **Base Path**: `/api/v1/contracts`

### createLeaseContract
* **Route**: `/api/v1/contracts/landlords`
* **Method**: `POST`
* **Authentication**: Access Token (LANDLORD only)
* **Request Body**:
  * `partnershipRequestId`, `leaseStartDate`, `leaseEndDate`, `monthlyRent`, `securityDeposit`, `yearlyIncrementPercent`, `paymentTerms`, `rulesAndConditions`, `additionalClauses`

### getLandlordContracts
* **Route**: `/api/v1/contracts/landlords`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)
* **Response Body (Success)**:
  * Returns list of lease contracts for the landlord.
  * *Supports pagination, sorting, search.*

### verifyLeaseContract
* **Route**: `/api/v1/contracts/landlords/:id/verify`
* **Method**: `PATCH`
* **Authentication**: Access Token (LANDLORD only)

### deleteLeaseContract (Landlord)
* **Route**: `/api/v1/contracts/landlords/:id`
* **Method**: `DELETE`
* **Authentication**: Access Token (LANDLORD only)

### getAgentContracts
* **Route**: `/api/v1/contracts/agents`
* **Method**: `GET`
* **Authentication**: Access Token (AGENT only)
* **Response Body (Success)**:
  * Returns list of lease contracts drafted for the agent.
  * *Supports pagination, sorting, search.*

### downloadLeaseContract
* **Route**: `/api/v1/contracts/agents/:id/download`
* **Method**: `GET`
* **Authentication**: Access Token (AGENT only)

### uploadSignedLeaseContract
* **Route**: `/api/v1/contracts/agents/:id/sign`
* **Method**: `PATCH`
* **Authentication**: Access Token (AGENT only)
* **File Upload**: `signedContractFile` (single PDF/image)
* **Request Body**:
  * `tenantSignatureUrl`

### submitSignedLeaseContract
* **Route**: `/api/v1/contracts/agents/:id/submit`
* **Method**: `PATCH`
* **Authentication**: Access Token (AGENT only)

### rejectLeaseContract (Agent)
* **Route**: `/api/v1/contracts/agents/:id/reject`
* **Method**: `PATCH`
* **Authentication**: Access Token (AGENT only)

### deleteLeaseContract (Agent)
* **Route**: `/api/v1/contracts/agents/:id`
* **Method**: `DELETE`
* **Authentication**: Access Token (AGENT only)

---

## 8. Partnerships Module
* **Base Path**: `/api/v1/partnerships`

### createPartnershipRequest
* **Route**: `/api/v1/partnerships/agents`
* **Method**: `POST`
* **Authentication**: Access Token (AGENT only)
* **File Upload**: `tenantIdentificationFile` (single image/PDF)
* **Request Body**:
  * `propertyId`, `unitId`, `tenantName`, `tenantPhone`, `tenantEmail`, `tenantAddress`, `proposedMoveIn`, `notes`, `monthlyRent`

### getMyPartnershipRequests
* **Route**: `/api/v1/partnerships/agents`
* **Method**: `GET`
* **Authentication**: Access Token (AGENT only)
* **Response Body (Success)**:
  * Returns list of partnerships created by the agent.
  * *Supports pagination, sorting, search.*

### getLandlordPartnershipRequests
* **Route**: `/api/v1/partnerships/landlords`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)
* **Response Body (Success)**:
  * Returns list of partnership requests received by the landlord.
  * *Supports pagination, sorting, search.*

### updatePartnershipStatus
* **Route**: `/api/v1/partnerships/landlords/:id`
* **Method**: `PATCH`
* **Authentication**: Access Token (LANDLORD only)
* **Request Body**:
  ```json
  {
    "status": "APPROVED", // Or "REJECTED"
    "notes": "Optional landlord remarks"
  }
  ```

### deletePartnershipRequest
* **Route**: `/api/v1/partnerships/agents/:id` (Also `/api/v1/partnerships/landlords/:id`)
* **Method**: `DELETE`
* **Authentication**: Access Token (AGENT or LANDLORD)

---

## 9. Commissions Module
* **Base Path**: `/api/v1/commissions`

### getMyCommissions (Agent)
* **Route**: `/api/v1/commissions/agents`
* **Method**: `GET`
* **Authentication**: Access Token (AGENT only)

### getLandlordCommissions
* **Route**: `/api/v1/commissions/landlords`
* **Method**: `GET`
* **Authentication**: Access Token (LANDLORD only)

### payCommission
* **Route**: `/api/v1/commissions/pay/:id`
* **Method**: `POST`
* **Authentication**: Access Token (LANDLORD only)
* **File Upload**: `receipt` (single image)

### verifyCommission
* **Route**: `/api/v1/commissions/verify/:id`
* **Method**: `POST`
* **Authentication**: Access Token (AGENT only)

---

## 10. Notifications Module
* **Base Path**: `/api/v1/notifications`

### getMyNotifications
* **Route**: `/api/v1/notifications/me`
* **Method**: `GET`
* **Authentication**: Access Token
* **Response Body (Success)**:
  * Returns a list of notifications, newest first, and `unreadCount`.
  * *Supports pagination, sorting, search.*

### markAllNotificationsRead
* **Route**: `/api/v1/notifications/mark-all-read`
* **Method**: `PATCH`
* **Authentication**: Access Token

### markNotificationRead
* **Route**: `/api/v1/notifications/:id/read`
* **Method**: `PATCH`
* **Authentication**: Access Token

### clearAllNotifications
* **Route**: `/api/v1/notifications/clear-all`
* **Method**: `DELETE`
* **Authentication**: Access Token

### deleteNotification
* **Route**: `/api/v1/notifications/:id`
* **Method**: `DELETE`
* **Authentication**: Access Token

---

## 11. Subscriptions Module
* **Base Path**: `/api/v1/subscriptions`

### getSubscriptionPlans
* **Route**: `/api/v1/subscriptions/plans`
* **Method**: `GET`
* **Authentication**: Access Token

### requestSubscription
* **Route**: `/api/v1/subscriptions/request`
* **Method**: `POST`
* **Authentication**: Access Token
* **File Upload**: `receipt` (single image proof)
* **Request Body**:
  * `planId`, `paymentMethod`, `transactionId`

### queueSubscription
* **Route**: `/api/v1/subscriptions/queue`
* **Method**: `POST`
* **Authentication**: Access Token
* **File Upload**: `receipt` (single image proof)

### cancelQueuedSubscription
* **Route**: `/api/v1/subscriptions/cancel-queued`
* **Method**: `DELETE`
* **Authentication**: Access Token

### getMySubscriptionStatus
* **Route**: `/api/v1/subscriptions/my-status`
* **Method**: `GET`
* **Authentication**: Access Token

### getMySubscriptionHistory
* **Route**: `/api/v1/subscriptions/my-history`
* **Method**: `GET`
* **Authentication**: Access Token

### getSubscriptionPaymentSettings
* **Route**: `/api/v1/subscriptions/payment-settings`
* **Method**: `GET`
* **Authentication**: Access Token

---

## 12. Landing Page Module
* **Base Path**: `/api/v1/landing-config`

### getLandingConfig
* **Route**: `/api/v1/landing-config`
* **Method**: `GET`
* **Authentication**: None

### updateLandingConfig
* **Route**: `/api/v1/landing-config/admin`
* **Method**: `PATCH`
* **Authentication**: Access Token (ADMIN only)

---

## 13. Assets Download Module
* **Base Path**: `/api/v1/assets`

### getAssetByKey
* **Route**: `/api/v1/assets/:key`
* **Method**: `GET`
* **Authentication**: None (Asset keys have high randomness UUIDs for public-but-secure access)
* **Response**: Binary stream of the requested asset (image, PDF, etc.)
