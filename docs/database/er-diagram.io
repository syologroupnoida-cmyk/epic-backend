// Epic Wedplanner | PostgreSQL | Generated from prisma/schema

Enum "UserRole" {
  "SUPER_ADMIN"
  "ADMIN"
  "VENDOR"
  "CLIENT"
}

Enum "EmailOtpPurpose" {
  "EMAIL_VERIFICATION"
  "PASSWORD_RESET"
  "LOGIN_2FA"
  "AADHAAR_VERIFICATION"
}

Enum "RegistrationVerificationChannel" {
  "EMAIL"
  "PHONE"
}

Enum "NotificationType" {
  "GENERAL"
  "KYC_SUBMITTED"
  "KYC_APPROVED"
  "KYC_REJECTED"
  "LEAD_ASSIGNED"
  "PAYMENT_STATUS_CHANGED"
  "ORDER_STATUS_CHANGED"
  "SALES_MEETING_STATUS_CHANGED"
}

Enum "KycStatus" {
  "PENDING"
  "SUBMITTED"
  "APPROVED"
  "REJECTED"
}

Enum "AuthProvider" {
  "LOCAL"
  "GOOGLE"
  "HYBRID"
}

Enum "CompanyType" {
  "PROPRIETORSHIP"
  "PARTNERSHIP"
  "LLP"
  "PVT_LTD"
  "PUBLIC_LTD"
  "OTHER"
}

Enum "ReferralSource" {
  "REFERENCE"
  "GOOGLE"
  "SOCIAL_MEDIA"
  "ADVERTISEMENT"
  "OTHER"
}

Enum "KycDocumentType" {
  "PAN"
  "GSTIN"
  "CIN"
  "AADHAR"
  "OTHER"
}

Enum "OfferingKind" {
  "SERVICE"
  "VENUE_PROPERTY"
}

Enum "VendorProfileStatus" {
  "DRAFT"
  "ACTIVE"
  "SUSPENDED"
}

Enum "CapabilityStatus" {
  "PENDING"
  "APPROVED"
  "REJECTED"
  "INACTIVE"
}

Enum "CapabilitySource" {
  "KYC"
  "VENDOR_PROFILE"
  "VENDOR_REQUEST"
  "ADMIN"
}

Enum "ListingStatus" {
  "DRAFT"
  "PENDING_REVIEW"
  "ACTIVE"
  "REJECTED"
  "PAUSED"
  "ARCHIVED"
}

Enum "ListingRevisionStatus" {
  "DRAFT"
  "PENDING_REVIEW"
  "REJECTED"
  "APPROVED"
  "CANCELLED"
}

Enum "ListingPriceType" {
  "FIXED"
  "STARTING_FROM"
  "PER_PERSON"
  "PER_PLATE"
  "PER_DAY"
  "CUSTOM"
}

Enum "ListingMediaType" {
  "IMAGE"
  "VIDEO"
}

Enum "LeadType" {
  "DIRECT"
  "SHARED"
}

Enum "LeadSourceType" {
  "VENDOR_PROFILE"
  "SERVICE_LISTING"
  "VENUE_PROPERTY"
  "GET_QUOTES"
}

Enum "LeadStatus" {
  "PENDING_REVIEW"
  "ACTIVE"
  "REJECTED"
  "SOLD_OUT"
  "EXPIRED"
  "CLOSED"
}

Enum "SubscriptionPlanKind" {
  "FREE"
  "PAID"
}

Enum "SubscriptionPlanTheme" {
  "BLUE"
  "PURPLE"
  "GOLD"
  "DARK"
}

Enum "VendorSubscriptionStatus" {
  "PENDING_PAYMENT"
  "ACTIVE"
  "EXPIRED"
  "CANCELLED"
}

Enum "WalletTransactionType" {
  "SIGNUP_BONUS"
  "SUBSCRIPTION_CREDIT"
  "WALLET_TOPUP"
  "LEAD_PURCHASE"
  "REFUND"
  "ADMIN_ADJUSTMENT"
}

Enum "LeadPurchaseStatus" {
  "PAID"
  "REFUNDED"
}

Enum "ContactUserType" {
  "CLIENT"
  "VENDOR"
  "GENERAL"
}

Enum "ContactMessageStatus" {
  "NEW"
  "IN_PROGRESS"
  "RESOLVED"
  "CLOSED"
}

Enum "VendorSalesMeetingStatus" {
  "PENDING"
  "CONFIRMED"
  "REJECTED"
  "CANCELLED"
  "COMPLETED"
  "NO_SHOW"
}

Enum "ImportedBusinessStatus" {
  "NEW"
  "CONTACTED"
  "INTERESTED"
  "REGISTERED"
  "NOT_INTERESTED"
  "INVALID"
}

Enum "EcommerceProductStatus" {
  "DRAFT"
  "ACTIVE"
  "ARCHIVED"
}

Enum "EcommerceInventoryMovementType" {
  "INITIAL_STOCK"
  "STOCK_RECEIVED"
  "MANUAL_ADJUSTMENT"
  "ORDER_RESERVED"
  "ORDER_RELEASED"
  "ORDER_SOLD"
  "RETURN_RECEIVED"
  "DAMAGED"
}

Enum "EcommerceOrderStatus" {
  "PAYMENT_PENDING"
  "PAID"
  "PROCESSING"
  "PACKED"
  "SHIPPED"
  "DELIVERED"
  "CANCELLED"
  "RETURN_REQUESTED"
  "RETURNED"
  "REFUNDED"
  "PAYMENT_EXPIRED"
}

Enum "PaymentPurpose" {
  "ECOMMERCE_ORDER"
  "VENDOR_SUBSCRIPTION"
  "WALLET_TOPUP"
}

Enum "PaymentStatus" {
  "CREATED"
  "PENDING"
  "PAID"
  "REFUND_PENDING"
  "FAILED"
  "REFUNDED"
}

Table "cities" {
  "id" TEXT [not null]
  "name" TEXT [not null]
  "slug" TEXT [not null]
  "stateName" TEXT [not null]
  "countryCode" TEXT [not null, default: 'IN']
  "isActive" BOOLEAN [not null, default: true]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "cities_pkey"]
    slug [unique, name: "cities_slug_key"]
    isActive [name: "cities_isActive_idx"]
    (name, stateName, countryCode) [unique, name: "cities_name_stateName_countryCode_key"]
  }
}

Table "contact_messages" {
  "id" TEXT [not null]
  "name" TEXT [not null]
  "email" TEXT
  "phone" TEXT
  "userType" ContactUserType [not null, default: 'GENERAL']
  "subject" TEXT
  "message" TEXT [not null]
  "status" ContactMessageStatus [not null, default: 'NEW']
  "adminNote" TEXT
  "handledByAdminId" TEXT
  "handledAt" TIMESTAMP(3)
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "contact_messages_pkey"]
    (status, createdAt) [name: "contact_messages_status_createdAt_idx"]
    (userType, createdAt) [name: "contact_messages_userType_createdAt_idx"]
    handledByAdminId [name: "contact_messages_handledByAdminId_idx"]
  }
}

Table "customer_profiles" {
  "userId" TEXT [not null]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    userId [pk, name: "customer_profiles_pkey"]
  }
}

Table "ecommerce_categories" {
  "id" TEXT [not null]
  "name" TEXT [not null]
  "slug" TEXT [not null]
  "description" TEXT
  "imageUrl" TEXT
  "imagePublicId" TEXT
  "isActive" BOOLEAN [not null, default: true]
  "sortOrder" INTEGER [not null, default: 0]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "ecommerce_categories_pkey"]
    slug [unique, name: "ecommerce_categories_slug_key"]
    (isActive, sortOrder) [name: "ecommerce_categories_isActive_sortOrder_idx"]
  }
}

Table "ecommerce_subcategories" {
  "id" TEXT [not null]
  "categoryId" TEXT [not null]
  "name" TEXT [not null]
  "slug" TEXT [not null]
  "description" TEXT
  "specificationTemplate" JSONB
  "isActive" BOOLEAN [not null, default: true]
  "sortOrder" INTEGER [not null, default: 0]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "ecommerce_subcategories_pkey"]
    slug [unique, name: "ecommerce_subcategories_slug_key"]
    (categoryId, isActive, sortOrder) [name: "ecommerce_subcategories_categoryId_isActive_sortOrder_idx"]
    (categoryId, name) [unique, name: "ecommerce_subcategories_categoryId_name_key"]
  }
}

Table "ecommerce_products" {
  "id" TEXT [not null]
  "categoryId" TEXT [not null]
  "subcategoryId" TEXT
  "title" TEXT [not null]
  "slug" TEXT [not null]
  "shortDescription" TEXT
  "description" TEXT [not null]
  "brandName" TEXT
  "specifications" JSONB
  "optionDefinitions" JSONB
  "status" EcommerceProductStatus [not null, default: 'DRAFT']
  "isFeatured" BOOLEAN [not null, default: false]
  "gstPercentage" INTEGER [not null, default: 0]
  "createdByAdminId" TEXT [not null]
  "publishedAt" TIMESTAMP(3)
  "archivedAt" TIMESTAMP(3)
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "ecommerce_products_pkey"]
    slug [unique, name: "ecommerce_products_slug_key"]
    (categoryId, status) [name: "ecommerce_products_categoryId_status_idx"]
    (subcategoryId, status) [name: "ecommerce_products_subcategoryId_status_idx"]
    (status, isFeatured, publishedAt) [name: "ecommerce_products_status_isFeatured_publishedAt_idx"]
  }
}

Table "ecommerce_product_images" {
  "id" TEXT [not null]
  "productId" TEXT [not null]
  "url" TEXT [not null]
  "publicId" TEXT
  "altText" TEXT
  "sortOrder" INTEGER [not null, default: 0]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]

  Indexes {
    id [pk, name: "ecommerce_product_images_pkey"]
    (productId, sortOrder) [name: "ecommerce_product_images_productId_sortOrder_idx"]
    (productId, url) [unique, name: "ecommerce_product_images_productId_url_key"]
  }
}

Table "ecommerce_product_variants" {
  "id" TEXT [not null]
  "productId" TEXT [not null]
  "sku" TEXT [not null]
  "barcode" TEXT
  "optionValues" JSONB
  "mrpAmountPaise" INTEGER [not null]
  "saleAmountPaise" INTEGER [not null]
  "costAmountPaise" INTEGER
  "weightGrams" INTEGER
  "imageUrl" TEXT
  "isActive" BOOLEAN [not null, default: true]
  "isDefault" BOOLEAN [not null, default: false]
  "onHandQuantity" INTEGER [not null, default: 0]
  "reservedQuantity" INTEGER [not null, default: 0]
  "lowStockThreshold" INTEGER [not null, default: 5]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "ecommerce_product_variants_pkey"]
    sku [unique, name: "ecommerce_product_variants_sku_key"]
    barcode [unique, name: "ecommerce_product_variants_barcode_key"]
    (productId, isActive) [name: "ecommerce_product_variants_productId_isActive_idx"]
  }
}

Table "ecommerce_inventory_movements" {
  "id" TEXT [not null]
  "variantId" TEXT [not null]
  "type" EcommerceInventoryMovementType [not null]
  "quantity" INTEGER [not null]
  "note" TEXT
  "adminId" TEXT
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]

  Indexes {
    id [pk, name: "ecommerce_inventory_movements_pkey"]
    (variantId, createdAt) [name: "ecommerce_inventory_movements_variantId_createdAt_idx"]
  }
}

Table "ecommerce_addresses" {
  "id" TEXT [not null]
  "userId" TEXT [not null]
  "fullName" TEXT [not null]
  "phone" TEXT [not null]
  "line1" TEXT [not null]
  "line2" TEXT
  "locality" TEXT
  "city" TEXT [not null]
  "state" TEXT [not null]
  "pincode" TEXT [not null]
  "countryCode" TEXT [not null, default: 'IN']
  "isDefault" BOOLEAN [not null, default: false]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "ecommerce_addresses_pkey"]
    (userId, isDefault) [name: "ecommerce_addresses_userId_isDefault_idx"]
  }
}

Table "ecommerce_carts" {
  "id" TEXT [not null]
  "userId" TEXT [not null]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "ecommerce_carts_pkey"]
    userId [unique, name: "ecommerce_carts_userId_key"]
  }
}

Table "ecommerce_cart_items" {
  "id" TEXT [not null]
  "cartId" TEXT [not null]
  "variantId" TEXT [not null]
  "quantity" INTEGER [not null]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "ecommerce_cart_items_pkey"]
    (cartId, variantId) [unique, name: "ecommerce_cart_items_cartId_variantId_key"]
  }
}

Table "ecommerce_wishlist_items" {
  "id" TEXT [not null]
  "userId" TEXT [not null]
  "productId" TEXT [not null]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]

  Indexes {
    id [pk, name: "ecommerce_wishlist_items_pkey"]
    (userId, createdAt) [name: "ecommerce_wishlist_items_userId_createdAt_idx"]
    (userId, productId) [unique, name: "ecommerce_wishlist_items_userId_productId_key"]
  }
}

Table "ecommerce_orders" {
  "id" TEXT [not null]
  "orderNumber" TEXT [not null]
  "userId" TEXT [not null]
  "status" EcommerceOrderStatus [not null, default: 'PAYMENT_PENDING']
  "subtotalAmountPaise" INTEGER [not null]
  "taxAmountPaise" INTEGER [not null, default: 0]
  "shippingAmountPaise" INTEGER [not null, default: 0]
  "totalAmountPaise" INTEGER [not null]
  "addressSnapshot" JSONB [not null]
  "reservedUntil" TIMESTAMP(3)
  "cancellationReason" TEXT
  "returnReason" TEXT
  "courierName" TEXT
  "trackingNumber" TEXT
  "trackingUrl" TEXT
  "shippedAt" TIMESTAMP(3)
  "deliveredAt" TIMESTAMP(3)
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "ecommerce_orders_pkey"]
    orderNumber [unique, name: "ecommerce_orders_orderNumber_key"]
    (userId, createdAt) [name: "ecommerce_orders_userId_createdAt_idx"]
    (status, reservedUntil) [name: "ecommerce_orders_status_reservedUntil_idx"]
  }
}

Table "ecommerce_order_items" {
  "id" TEXT [not null]
  "orderId" TEXT [not null]
  "variantId" TEXT [not null]
  "productSnapshot" JSONB [not null]
  "unitAmountPaise" INTEGER [not null]
  "quantity" INTEGER [not null]
  "totalAmountPaise" INTEGER [not null]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]

  Indexes {
    id [pk, name: "ecommerce_order_items_pkey"]
    orderId [name: "ecommerce_order_items_orderId_idx"]
  }
}

Table "email_otps" {
  "id" TEXT [not null]
  "userId" TEXT [not null]
  "codeHash" TEXT [not null]
  "purpose" EmailOtpPurpose [not null]
  "expiresAt" TIMESTAMP(3) [not null]
  "consumedAt" TIMESTAMP(3)
  "attempts" INTEGER [not null, default: 0]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]

  Indexes {
    id [pk, name: "email_otps_pkey"]
    (userId, purpose) [name: "email_otps_userId_purpose_idx"]
    expiresAt [name: "email_otps_expiresAt_idx"]
  }
}

Table "imported_businesses" {
  "id" TEXT [not null]
  "slug" TEXT [not null]
  "keyword" TEXT
  "location" TEXT
  "businessName" TEXT [not null]
  "category" TEXT
  "website" TEXT
  "phone" TEXT
  "emails" "TEXT[]"
  "address" TEXT
  "city" TEXT
  "state" TEXT
  "pincode" TEXT
  "rating" DECIMAL(2,1)
  "reviewCount" INTEGER
  "googleCid" TEXT
  "source" TEXT [not null, default: 'CSV_IMPORT']
  "status" ImportedBusinessStatus [not null, default: 'NEW']
  "isPublished" BOOLEAN [not null, default: true]
  "salesNote" TEXT
  "lastContactedAt" TIMESTAMP(3)
  "registeredVendorUserId" TEXT
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "imported_businesses_pkey"]
    slug [unique, name: "imported_businesses_slug_key"]
    googleCid [unique, name: "imported_businesses_googleCid_key"]
    registeredVendorUserId [unique, name: "imported_businesses_registeredVendorUserId_key"]
    (isPublished, createdAt) [name: "imported_businesses_isPublished_createdAt_idx"]
    (status, createdAt) [name: "imported_businesses_status_createdAt_idx"]
    businessName [name: "imported_businesses_businessName_idx"]
    city [name: "imported_businesses_city_idx"]
  }
}

Table "business_import_batches" {
  "id" TEXT [not null]
  "fileName" TEXT [not null]
  "totalRows" INTEGER [not null]
  "importedRows" INTEGER [not null]
  "duplicateRows" INTEGER [not null]
  "failedRows" INTEGER [not null]
  "errorSummary" JSONB
  "uploadedById" TEXT [not null]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]

  Indexes {
    id [pk, name: "business_import_batches_pkey"]
    createdAt [name: "business_import_batches_createdAt_idx"]
    uploadedById [name: "business_import_batches_uploadedById_idx"]
  }
}

Table "leads" {
  "id" TEXT [not null]
  "leadType" LeadType [not null]
  "sourceType" LeadSourceType [not null]
  "targetVendorUserId" TEXT
  "serviceListingId" TEXT
  "venuePropertyListingId" TEXT
  "serviceCategoryId" TEXT
  "serviceSubcategoryId" TEXT
  "cityId" TEXT [not null]
  "customerName" TEXT [not null]
  "customerPhone" TEXT [not null]
  "customerEmail" TEXT
  "eventDate" TIMESTAMP(3)
  "guestCount" INTEGER
  "budgetMin" INTEGER
  "budgetMax" INTEGER
  "message" TEXT
  "basePrice" INTEGER
  "maxBuyerCount" INTEGER [not null, default: 1]
  "soldCount" INTEGER [not null, default: 0]
  "status" LeadStatus [not null]
  "reviewedAt" TIMESTAMP(3)
  "reviewedByAdminId" TEXT
  "rejectionReason" TEXT
  "closedAt" TIMESTAMP(3)
  "closedByAdminId" TEXT
  "closureReason" TEXT
  "expiresAt" TIMESTAMP(3)
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "leads_pkey"]
    (targetVendorUserId, status) [name: "leads_targetVendorUserId_status_idx"]
    (status, leadType) [name: "leads_status_leadType_idx"]
    (cityId, status) [name: "leads_cityId_status_idx"]
    (serviceCategoryId, status) [name: "leads_serviceCategoryId_status_idx"]
    (serviceSubcategoryId, status) [name: "leads_serviceSubcategoryId_status_idx"]
    serviceListingId [name: "leads_serviceListingId_idx"]
    venuePropertyListingId [name: "leads_venuePropertyListingId_idx"]
  }
}

Table "lead_purchases" {
  "id" TEXT [not null]
  "leadId" TEXT [not null]
  "vendorUserId" TEXT [not null]
  "subscriptionPlanId" TEXT
  "amount" INTEGER [not null]
  "status" LeadPurchaseStatus [not null, default: 'PAID']
  "purchasedAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "lead_purchases_pkey"]
    (vendorUserId, purchasedAt) [name: "lead_purchases_vendorUserId_purchasedAt_idx"]
    (leadId, status) [name: "lead_purchases_leadId_status_idx"]
    (leadId, vendorUserId) [unique, name: "lead_purchases_leadId_vendorUserId_key"]
  }
}

Table "notifications" {
  "id" TEXT [not null]
  "userId" TEXT [not null]
  "type" NotificationType [not null]
  "title" TEXT [not null]
  "message" TEXT [not null]
  "actionUrl" TEXT
  "metadata" JSONB
  "readAt" TIMESTAMP(3)
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]

  Indexes {
    id [pk, name: "notifications_pkey"]
    (userId, readAt, createdAt) [name: "notifications_userId_readAt_createdAt_idx"]
  }
}

Table "payments" {
  "id" TEXT [not null]
  "userId" TEXT [not null]
  "purpose" PaymentPurpose [not null]
  "referenceId" TEXT [not null]
  "amountPaise" INTEGER [not null]
  "currency" TEXT [not null, default: 'INR']
  "status" PaymentStatus [not null, default: 'CREATED']
  "gateway" TEXT [not null, default: 'RAZORPAY']
  "gatewayOrderId" TEXT
  "gatewayPaymentId" TEXT
  "gatewayRefundId" TEXT
  "refundAmountPaise" INTEGER
  "refundStatus" TEXT
  "refundRequestedAt" TIMESTAMP(3)
  "refundedAt" TIMESTAMP(3)
  "failureCode" TEXT
  "failureDescription" TEXT
  "paidAt" TIMESTAMP(3)
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "payments_pkey"]
    gatewayOrderId [unique, name: "payments_gatewayOrderId_key"]
    gatewayPaymentId [unique, name: "payments_gatewayPaymentId_key"]
    gatewayRefundId [unique, name: "payments_gatewayRefundId_key"]
    (userId, createdAt) [name: "payments_userId_createdAt_idx"]
    (purpose, referenceId) [name: "payments_purpose_referenceId_idx"]
    (status, createdAt) [name: "payments_status_createdAt_idx"]
  }
}

Table "payment_webhook_events" {
  "id" TEXT [not null]
  "gateway" TEXT [not null, default: 'RAZORPAY']
  "gatewayEventId" TEXT
  "eventType" TEXT [not null]
  "payload" JSONB [not null]
  "processedAt" TIMESTAMP(3)
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]

  Indexes {
    id [pk, name: "payment_webhook_events_pkey"]
    gatewayEventId [unique, name: "payment_webhook_events_gatewayEventId_key"]
    (eventType, createdAt) [name: "payment_webhook_events_eventType_createdAt_idx"]
  }
}

Table "refresh_tokens" {
  "id" TEXT [not null]
  "token" TEXT [not null]
  "userId" TEXT [not null]
  "isRevoked" BOOLEAN [not null, default: false]
  "expiresAt" TIMESTAMP(3) [not null]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]

  Indexes {
    id [pk, name: "refresh_tokens_pkey"]
    token [unique, name: "refresh_tokens_token_key"]
    userId [name: "refresh_tokens_userId_idx"]
    expiresAt [name: "refresh_tokens_expiresAt_idx"]
  }
}

Table "registration_verifications" {
  "id" TEXT [not null]
  "channel" RegistrationVerificationChannel [not null]
  "identifier" TEXT [not null]
  "codeHash" TEXT [not null]
  "attempts" INTEGER [not null, default: 0]
  "expiresAt" TIMESTAMP(3) [not null]
  "verifiedAt" TIMESTAMP(3)
  "tokenHash" TEXT
  "tokenExpiresAt" TIMESTAMP(3)
  "consumedAt" TIMESTAMP(3)
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]

  Indexes {
    id [pk, name: "registration_verifications_pkey"]
    tokenHash [unique, name: "registration_verifications_tokenHash_key"]
    (channel, identifier, createdAt) [name: "registration_verifications_channel_identifier_createdAt_idx"]
    expiresAt [name: "registration_verifications_expiresAt_idx"]
  }
}

Table "service_categories" {
  "id" TEXT [not null]
  "name" TEXT [not null]
  "slug" TEXT [not null]
  "description" TEXT
  "imageUrl" TEXT
  "imagePublicId" TEXT
  "offeringKind" OfferingKind [not null, default: 'SERVICE']
  "isActive" BOOLEAN [not null, default: true]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "service_categories_pkey"]
    name [unique, name: "service_categories_name_key"]
    slug [unique, name: "service_categories_slug_key"]
    (offeringKind, isActive) [name: "service_categories_offeringKind_isActive_idx"]
  }
}

Table "service_subcategories" {
  "id" TEXT [not null]
  "name" TEXT [not null]
  "slug" TEXT [not null]
  "description" TEXT
  "imageUrl" TEXT
  "imagePublicId" TEXT
  "serviceCategoryId" TEXT [not null]
  "isActive" BOOLEAN [not null, default: true]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "service_subcategories_pkey"]
    slug [unique, name: "service_subcategories_slug_key"]
    serviceCategoryId [name: "service_subcategories_serviceCategoryId_idx"]
    isActive [name: "service_subcategories_isActive_idx"]
    (serviceCategoryId, name) [unique, name: "service_subcategories_serviceCategoryId_name_key"]
  }
}

Table "subscription_plans" {
  "id" TEXT [not null]
  "code" TEXT [not null]
  "kind" SubscriptionPlanKind [not null]
  "displayName" TEXT [not null]
  "shortDescription" TEXT [not null]
  "monthlyPrice" INTEGER [not null]
  "directLeadPrice" INTEGER [not null]
  "walletCreditPerBillingCycle" INTEGER [not null, default: 0]
  "maxActiveServiceListings" INTEGER [not null]
  "maxActiveVenueProperties" INTEGER [not null]
  "maxDirectLeadPurchasesPerMonth" INTEGER [not null]
  "maxSharedLeadPurchasesPerMonth" INTEGER [not null]
  "maxMediaPerListing" INTEGER [not null]
  "featuredListingSlots" INTEGER [not null]
  "benefits" "TEXT[]" [default: `ARRAY[]::TEXT[]`]
  "badgeText" TEXT
  "theme" SubscriptionPlanTheme [not null, default: 'BLUE']
  "ctaText" TEXT [not null]
  "sortOrder" INTEGER [not null, default: 0]
  "isFeatured" BOOLEAN [not null, default: false]
  "isActive" BOOLEAN [not null, default: false]
  "isDefault" BOOLEAN [not null, default: false]
  "isPurchasable" BOOLEAN [not null, default: true]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "subscription_plans_pkey"]
    code [unique, name: "subscription_plans_code_key"]
    (isActive, sortOrder) [name: "subscription_plans_isActive_sortOrder_idx"]
    (kind, isActive) [name: "subscription_plans_kind_isActive_idx"]
  }
}

Table "users" {
  "id" TEXT [not null]
  "firstName" TEXT [not null]
  "lastName" TEXT [not null]
  "email" TEXT [not null]
  "phone" TEXT
  "password" TEXT
  "googleId" TEXT
  "avatarUrl" TEXT
  "authProvider" AuthProvider [not null, default: 'LOCAL']
  "role" UserRole [not null, default: 'CLIENT']
  "isActive" BOOLEAN [not null, default: true]
  "emailVerifiedAt" TIMESTAMP(3)
  "phoneVerifiedAt" TIMESTAMP(3)
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "users_pkey"]
    email [unique, name: "users_email_key"]
    phone [unique, name: "users_phone_key"]
    googleId [unique, name: "users_googleId_key"]
    role [name: "users_role_idx"]
  }
}

Table "vendor_capabilities" {
  "id" TEXT [not null]
  "vendorUserId" TEXT [not null]
  "serviceSubcategoryId" TEXT [not null]
  "status" CapabilityStatus [not null, default: 'PENDING']
  "source" CapabilitySource [not null, default: 'KYC']
  "reviewedAt" TIMESTAMP(3)
  "reviewedByAdminId" TEXT
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "vendor_capabilities_pkey"]
    (vendorUserId, status) [name: "vendor_capabilities_vendorUserId_status_idx"]
    (serviceSubcategoryId, status) [name: "vendor_capabilities_serviceSubcategoryId_status_idx"]
    (vendorUserId, serviceSubcategoryId) [unique, name: "vendor_capabilities_vendorUserId_serviceSubcategoryId_key"]
  }
}

Table "vendor_kyc" {
  "vendorUserId" TEXT [not null]
  "businessName" TEXT
  "contactPerson" TEXT
  "logoName" TEXT
  "description" TEXT
  "whatsappNumber" TEXT
  "primaryCityId" TEXT
  "primaryOperatingCity" TEXT
  "serviceCategoryIds" "TEXT[]" [default: `ARRAY[]::TEXT[]`]
  "serviceSubcategoryIds" "TEXT[]" [default: `ARRAY[]::TEXT[]`]
  "addressStreet" TEXT
  "addressLocality" TEXT
  "addressCity" TEXT
  "addressState" TEXT
  "addressPincode" TEXT
  "addressCountryCode" TEXT [not null, default: 'IN']
  "source" "TEXT[]" [default: `ARRAY[]::TEXT[]`]
  "sourceNote" TEXT
  "declaredDocumentStatus" JSONB
  "companyName" TEXT
  "companyType" CompanyType
  "companySinceYears" INTEGER
  "teamSize" INTEGER
  "companyLogoUrl" TEXT
  "country" TEXT
  "officeAddress" TEXT
  "officeCity" TEXT
  "officeState" TEXT
  "services" "TEXT[]" [default: `ARRAY[]::TEXT[]`]
  "destinations" "TEXT[]" [default: `ARRAY[]::TEXT[]`]
  "dailyLeadRequirement" INTEGER
  "websiteUrl" TEXT
  "facebookUrl" TEXT
  "instagramUrl" TEXT
  "referralSource" ReferralSource
  "otherSource" TEXT
  "marketplaceWorked" BOOLEAN [not null, default: false]
  "agreedTerms" BOOLEAN [not null, default: false]
  "declaredTrue" BOOLEAN [not null, default: false]
  "submittedAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "reviewedAt" TIMESTAMP(3)
  "reviewedByAdminId" TEXT
  "rejectionReason" TEXT

  Indexes {
    vendorUserId [pk, name: "vendor_kyc_pkey"]
    primaryCityId [name: "vendor_kyc_primaryCityId_idx"]
  }
}

Table "vendor_kyc_documents" {
  "id" TEXT [not null]
  "vendorUserId" TEXT [not null]
  "type" KycDocumentType [not null]
  "documentNumber" TEXT
  "documentUrl" TEXT
  "documentPublicId" TEXT
  "isVerified" BOOLEAN [not null, default: false]
  "verifiedAt" TIMESTAMP(3)
  "verifiedByAdminId" TEXT
  "notes" TEXT
  "thirdPartyVerified" BOOLEAN [not null, default: false]
  "thirdPartyProvider" TEXT
  "thirdPartyVerifiedAt" TIMESTAMP(3)
  "thirdPartyResponse" JSONB
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "vendor_kyc_documents_pkey"]
    (vendorUserId, type) [unique, name: "vendor_kyc_documents_vendorUserId_type_key"]
  }
}

Table "vendor_listings" {
  "id" TEXT [not null]
  "vendorUserId" TEXT [not null]
  "listingType" OfferingKind [not null, default: 'SERVICE']
  "title" TEXT [not null]
  "slug" TEXT [not null]
  "description" TEXT [not null]
  "startingPrice" INTEGER [not null]
  "priceType" ListingPriceType [not null, default: 'STARTING_FROM']
  "cityId" TEXT [not null]
  "metadata" JSONB
  "status" ListingStatus [not null, default: 'DRAFT']
  "submittedAt" TIMESTAMP(3)
  "reviewedAt" TIMESTAMP(3)
  "reviewedByAdminId" TEXT
  "rejectionReason" TEXT
  "pausedAt" TIMESTAMP(3)
  "pausedByAdminId" TEXT
  "pauseReason" TEXT
  "archivedAt" TIMESTAMP(3)
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "vendor_listings_pkey"]
    slug [unique, name: "vendor_listings_slug_key"]
    (vendorUserId, status) [name: "vendor_listings_vendorUserId_status_idx"]
    (cityId, status) [name: "vendor_listings_cityId_status_idx"]
    (status, listingType) [name: "vendor_listings_status_listingType_idx"]
  }
}

Table "vendor_listing_revisions" {
  "id" TEXT [not null]
  "listingId" TEXT [not null]
  "vendorUserId" TEXT [not null]
  "payload" JSONB [not null]
  "status" ListingRevisionStatus [not null, default: 'DRAFT']
  "submittedAt" TIMESTAMP(3)
  "reviewedAt" TIMESTAMP(3)
  "reviewedByAdminId" TEXT
  "rejectionReason" TEXT
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "vendor_listing_revisions_pkey"]
    (listingId, status) [name: "vendor_listing_revisions_listingId_status_idx"]
    (vendorUserId, status) [name: "vendor_listing_revisions_vendorUserId_status_idx"]
    (status, submittedAt) [name: "vendor_listing_revisions_status_submittedAt_idx"]
  }
}

Table "listing_service_areas" {
  "id" TEXT [not null]
  "listingId" TEXT [not null]
  "cityId" TEXT [not null]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]

  Indexes {
    id [pk, name: "listing_service_areas_pkey"]
    (cityId, listingId) [name: "listing_service_areas_cityId_listingId_idx"]
    (listingId, cityId) [unique, name: "listing_service_areas_listingId_cityId_key"]
  }
}

Table "listing_service_components" {
  "id" TEXT [not null]
  "listingId" TEXT [not null]
  "serviceSubcategoryId" TEXT [not null]
  "price" INTEGER
  "metadata" JSONB
  "sortOrder" INTEGER [not null, default: 0]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "listing_service_components_pkey"]
    serviceSubcategoryId [name: "listing_service_components_serviceSubcategoryId_idx"]
    (listingId, serviceSubcategoryId) [unique, name: "listing_service_components_listingId_serviceSubcategoryId_key"]
  }
}

Table "listing_media" {
  "id" TEXT [not null]
  "listingId" TEXT [not null]
  "url" TEXT [not null]
  "publicId" TEXT [not null]
  "mediaType" ListingMediaType [not null, default: 'IMAGE']
  "sortOrder" INTEGER [not null, default: 0]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "listing_media_pkey"]
    (listingId, sortOrder) [name: "listing_media_listingId_sortOrder_idx"]
    (listingId, publicId) [unique, name: "listing_media_listingId_publicId_key"]
  }
}

Table "vendor_profiles" {
  "userId" TEXT [not null]
  "kycStatus" KycStatus [not null, default: 'PENDING']
  "businessName" TEXT
  "slug" TEXT
  "about" TEXT
  "logoUrl" TEXT
  "logoPublicId" TEXT
  "primaryCityId" TEXT
  "profileStatus" VendorProfileStatus [not null, default: 'DRAFT']
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    userId [pk, name: "vendor_profiles_pkey"]
    slug [unique, name: "vendor_profiles_slug_key"]
    kycStatus [name: "vendor_profiles_kycStatus_idx"]
    profileStatus [name: "vendor_profiles_profileStatus_idx"]
    primaryCityId [name: "vendor_profiles_primaryCityId_idx"]
  }
}

Table "vendor_sales_meetings" {
  "id" TEXT [not null]
  "vendorUserId" TEXT [not null]
  "requestedStartAt" TIMESTAMP(3) [not null]
  "requestedEndAt" TIMESTAMP(3) [not null]
  "scheduledStartAt" TIMESTAMP(3)
  "scheduledEndAt" TIMESTAMP(3)
  "meetingUrl" TEXT
  "vendorNote" TEXT
  "vendorMessage" TEXT
  "adminNote" TEXT
  "status" VendorSalesMeetingStatus [not null, default: 'PENDING']
  "reviewedByAdminId" TEXT
  "reviewedAt" TIMESTAMP(3)
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "vendor_sales_meetings_pkey"]
    (vendorUserId, status, requestedStartAt) [name: "vendor_sales_meetings_vendorUserId_status_requestedStartAt_idx"]
    (status, scheduledStartAt) [name: "vendor_sales_meetings_status_scheduledStartAt_idx"]
    reviewedByAdminId [name: "vendor_sales_meetings_reviewedByAdminId_idx"]
  }
}

Table "vendor_subscriptions" {
  "id" TEXT [not null]
  "vendorUserId" TEXT [not null]
  "planId" TEXT [not null]
  "status" VendorSubscriptionStatus [not null, default: 'PENDING_PAYMENT']
  "amount" INTEGER [not null]
  "startedAt" TIMESTAMP(3)
  "endsAt" TIMESTAMP(3)
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "vendor_subscriptions_pkey"]
    (vendorUserId, status, endsAt) [name: "vendor_subscriptions_vendorUserId_status_endsAt_idx"]
    (planId, status) [name: "vendor_subscriptions_planId_status_idx"]
  }
}

Table "vendor_wallets" {
  "vendorUserId" TEXT [not null]
  "balance" INTEGER [not null, default: 0]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    vendorUserId [pk, name: "vendor_wallets_pkey"]
  }
}

Table "wallet_transactions" {
  "id" TEXT [not null]
  "vendorUserId" TEXT [not null]
  "amount" INTEGER [not null]
  "balanceAfter" INTEGER [not null]
  "type" WalletTransactionType [not null]
  "description" TEXT [not null]
  "referenceType" TEXT
  "referenceId" TEXT
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]

  Indexes {
    id [pk, name: "wallet_transactions_pkey"]
    (vendorUserId, createdAt) [name: "wallet_transactions_vendorUserId_createdAt_idx"]
    (referenceType, referenceId) [name: "wallet_transactions_referenceType_referenceId_idx"]
  }
}

Table "venue_property_listings" {
  "id" TEXT [not null]
  "vendorUserId" TEXT [not null]
  "title" TEXT [not null]
  "slug" TEXT [not null]
  "description" TEXT [not null]
  "startingPrice" INTEGER [not null]
  "priceType" ListingPriceType [not null, default: 'STARTING_FROM']
  "cityId" TEXT [not null]
  "address" JSONB [not null]
  "capacityMin" INTEGER
  "capacityMax" INTEGER
  "rooms" INTEGER
  "parkingCapacity" INTEGER
  "amenities" "TEXT[]" [default: `ARRAY[]::TEXT[]`]
  "metadata" JSONB
  "status" ListingStatus [not null, default: 'DRAFT']
  "submittedAt" TIMESTAMP(3)
  "reviewedAt" TIMESTAMP(3)
  "reviewedByAdminId" TEXT
  "rejectionReason" TEXT
  "pausedAt" TIMESTAMP(3)
  "pausedByAdminId" TEXT
  "pauseReason" TEXT
  "archivedAt" TIMESTAMP(3)
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]
  "updatedAt" TIMESTAMP(3) [not null]

  Indexes {
    id [pk, name: "venue_property_listings_pkey"]
    slug [unique, name: "venue_property_listings_slug_key"]
    (vendorUserId, status) [name: "venue_property_listings_vendorUserId_status_idx"]
    (cityId, status) [name: "venue_property_listings_cityId_status_idx"]
    status [name: "venue_property_listings_status_idx"]
  }
}

Table "venue_property_types" {
  "id" TEXT [not null]
  "venuePropertyId" TEXT [not null]
  "serviceSubcategoryId" TEXT [not null]
  "sortOrder" INTEGER [not null, default: 0]

  Indexes {
    id [pk, name: "venue_property_types_pkey"]
    serviceSubcategoryId [name: "venue_property_types_serviceSubcategoryId_idx"]
    (venuePropertyId, serviceSubcategoryId) [unique, name: "venue_property_types_venuePropertyId_serviceSubcategoryId_key"]
  }
}

Table "venue_property_media" {
  "id" TEXT [not null]
  "venuePropertyId" TEXT [not null]
  "url" TEXT [not null]
  "publicId" TEXT [not null]
  "mediaType" ListingMediaType [not null, default: 'IMAGE']
  "sortOrder" INTEGER [not null, default: 0]
  "createdAt" TIMESTAMP(3) [not null, default: `CURRENT_TIMESTAMP`]

  Indexes {
    id [pk, name: "venue_property_media_pkey"]
    (venuePropertyId, sortOrder) [name: "venue_property_media_venuePropertyId_sortOrder_idx"]
    (venuePropertyId, publicId) [unique, name: "venue_property_media_venuePropertyId_publicId_key"]
  }
}

Ref "customer_profiles_userId_fkey":"users"."id" - "customer_profiles"."userId" [update: cascade, delete: cascade]

Ref "ecommerce_subcategories_categoryId_fkey":"ecommerce_categories"."id" < "ecommerce_subcategories"."categoryId" [update: cascade, delete: restrict]

Ref "ecommerce_products_categoryId_fkey":"ecommerce_categories"."id" < "ecommerce_products"."categoryId" [update: cascade, delete: restrict]

Ref "ecommerce_products_subcategoryId_fkey":"ecommerce_subcategories"."id" < "ecommerce_products"."subcategoryId" [update: cascade, delete: restrict]

Ref "ecommerce_product_images_productId_fkey":"ecommerce_products"."id" < "ecommerce_product_images"."productId" [update: cascade, delete: cascade]

Ref "ecommerce_product_variants_productId_fkey":"ecommerce_products"."id" < "ecommerce_product_variants"."productId" [update: cascade, delete: cascade]

Ref "ecommerce_inventory_movements_variantId_fkey":"ecommerce_product_variants"."id" < "ecommerce_inventory_movements"."variantId" [update: cascade, delete: cascade]

Ref "ecommerce_addresses_userId_fkey":"users"."id" < "ecommerce_addresses"."userId" [update: cascade, delete: cascade]

Ref "ecommerce_carts_userId_fkey":"users"."id" - "ecommerce_carts"."userId" [update: cascade, delete: cascade]

Ref "ecommerce_cart_items_cartId_fkey":"ecommerce_carts"."id" < "ecommerce_cart_items"."cartId" [update: cascade, delete: cascade]

Ref "ecommerce_cart_items_variantId_fkey":"ecommerce_product_variants"."id" < "ecommerce_cart_items"."variantId" [update: cascade, delete: restrict]

Ref "ecommerce_wishlist_items_userId_fkey":"users"."id" < "ecommerce_wishlist_items"."userId" [update: cascade, delete: cascade]

Ref "ecommerce_wishlist_items_productId_fkey":"ecommerce_products"."id" < "ecommerce_wishlist_items"."productId" [update: cascade, delete: cascade]

Ref "ecommerce_orders_userId_fkey":"users"."id" < "ecommerce_orders"."userId" [update: cascade, delete: restrict]

Ref "ecommerce_order_items_orderId_fkey":"ecommerce_orders"."id" < "ecommerce_order_items"."orderId" [update: cascade, delete: cascade]

Ref "ecommerce_order_items_variantId_fkey":"ecommerce_product_variants"."id" < "ecommerce_order_items"."variantId" [update: cascade, delete: restrict]

Ref "email_otps_userId_fkey":"users"."id" < "email_otps"."userId" [update: cascade, delete: cascade]

Ref "imported_businesses_registeredVendorUserId_fkey":"vendor_profiles"."userId" - "imported_businesses"."registeredVendorUserId" [update: cascade, delete: set null]

Ref "leads_targetVendorUserId_fkey":"vendor_profiles"."userId" < "leads"."targetVendorUserId" [update: cascade, delete: set null]

Ref "leads_serviceListingId_fkey":"vendor_listings"."id" < "leads"."serviceListingId" [update: cascade, delete: set null]

Ref "leads_venuePropertyListingId_fkey":"venue_property_listings"."id" < "leads"."venuePropertyListingId" [update: cascade, delete: set null]

Ref "leads_cityId_fkey":"cities"."id" < "leads"."cityId" [update: cascade, delete: restrict]

Ref "leads_serviceCategoryId_fkey":"service_categories"."id" < "leads"."serviceCategoryId" [update: cascade, delete: set null]

Ref "leads_serviceSubcategoryId_fkey":"service_subcategories"."id" < "leads"."serviceSubcategoryId" [update: cascade, delete: set null]

Ref "lead_purchases_leadId_fkey":"leads"."id" < "lead_purchases"."leadId" [update: cascade, delete: cascade]

Ref "lead_purchases_vendorUserId_fkey":"vendor_profiles"."userId" < "lead_purchases"."vendorUserId" [update: cascade, delete: cascade]

Ref "lead_purchases_subscriptionPlanId_fkey":"subscription_plans"."id" < "lead_purchases"."subscriptionPlanId" [update: cascade, delete: set null]

Ref "notifications_userId_fkey":"users"."id" < "notifications"."userId" [update: cascade, delete: cascade]

Ref "payments_userId_fkey":"users"."id" < "payments"."userId" [update: cascade, delete: restrict]

Ref "refresh_tokens_userId_fkey":"users"."id" < "refresh_tokens"."userId" [update: cascade, delete: cascade]

Ref "service_subcategories_serviceCategoryId_fkey":"service_categories"."id" < "service_subcategories"."serviceCategoryId" [update: cascade, delete: restrict]

Ref "vendor_capabilities_vendorUserId_fkey":"vendor_profiles"."userId" < "vendor_capabilities"."vendorUserId" [update: cascade, delete: cascade]

Ref "vendor_capabilities_serviceSubcategoryId_fkey":"service_subcategories"."id" < "vendor_capabilities"."serviceSubcategoryId" [update: cascade, delete: restrict]

Ref "vendor_kyc_vendorUserId_fkey":"vendor_profiles"."userId" - "vendor_kyc"."vendorUserId" [update: cascade, delete: cascade]

Ref "vendor_kyc_primaryCityId_fkey":"cities"."id" < "vendor_kyc"."primaryCityId" [update: cascade, delete: set null]

Ref "vendor_kyc_documents_vendorUserId_fkey":"vendor_profiles"."userId" < "vendor_kyc_documents"."vendorUserId" [update: cascade, delete: cascade]

Ref "vendor_listings_vendorUserId_fkey":"vendor_profiles"."userId" < "vendor_listings"."vendorUserId" [update: cascade, delete: cascade]

Ref "vendor_listings_cityId_fkey":"cities"."id" < "vendor_listings"."cityId" [update: cascade, delete: restrict]

Ref "vendor_listing_revisions_listingId_fkey":"vendor_listings"."id" < "vendor_listing_revisions"."listingId" [update: cascade, delete: cascade]

Ref "listing_service_areas_listingId_fkey":"vendor_listings"."id" < "listing_service_areas"."listingId" [update: cascade, delete: cascade]

Ref "listing_service_areas_cityId_fkey":"cities"."id" < "listing_service_areas"."cityId" [update: cascade, delete: restrict]

Ref "listing_service_components_listingId_fkey":"vendor_listings"."id" < "listing_service_components"."listingId" [update: cascade, delete: cascade]

Ref "listing_service_components_serviceSubcategoryId_fkey":"service_subcategories"."id" < "listing_service_components"."serviceSubcategoryId" [update: cascade, delete: restrict]

Ref "listing_media_listingId_fkey":"vendor_listings"."id" < "listing_media"."listingId" [update: cascade, delete: cascade]

Ref "vendor_profiles_userId_fkey":"users"."id" - "vendor_profiles"."userId" [update: cascade, delete: cascade]

Ref "vendor_profiles_primaryCityId_fkey":"cities"."id" < "vendor_profiles"."primaryCityId" [update: cascade, delete: set null]

Ref "vendor_sales_meetings_vendorUserId_fkey":"vendor_profiles"."userId" < "vendor_sales_meetings"."vendorUserId" [update: cascade, delete: cascade]

Ref "vendor_subscriptions_vendorUserId_fkey":"vendor_profiles"."userId" < "vendor_subscriptions"."vendorUserId" [update: cascade, delete: cascade]

Ref "vendor_subscriptions_planId_fkey":"subscription_plans"."id" < "vendor_subscriptions"."planId" [update: cascade, delete: restrict]

Ref "vendor_wallets_vendorUserId_fkey":"vendor_profiles"."userId" - "vendor_wallets"."vendorUserId" [update: cascade, delete: cascade]

Ref "wallet_transactions_vendorUserId_fkey":"vendor_wallets"."vendorUserId" < "wallet_transactions"."vendorUserId" [update: cascade, delete: cascade]

Ref "venue_property_listings_vendorUserId_fkey":"vendor_profiles"."userId" < "venue_property_listings"."vendorUserId" [update: cascade, delete: cascade]

Ref "venue_property_listings_cityId_fkey":"cities"."id" < "venue_property_listings"."cityId" [update: cascade, delete: restrict]

Ref "venue_property_types_venuePropertyId_fkey":"venue_property_listings"."id" < "venue_property_types"."venuePropertyId" [update: cascade, delete: cascade]

Ref "venue_property_types_serviceSubcategoryId_fkey":"service_subcategories"."id" < "venue_property_types"."serviceSubcategoryId" [update: cascade, delete: restrict]

Ref "venue_property_media_venuePropertyId_fkey":"venue_property_listings"."id" < "venue_property_media"."venuePropertyId" [update: cascade, delete: cascade]
