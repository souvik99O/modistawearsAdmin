const {onCall} = require("firebase-functions/v2/https");
const {HttpsError} = require("firebase-functions/v2/https");
const admin = require("firebase-admin");

if (!admin.apps.length) {
  admin.initializeApp();
}

/**
 * Function to get access token from Qikink API
 * @return {Promise<string>} Access token
 */
async function getAccessToken() {
  try {
    console.log("🔑 Starting token request...");

    // Use environment variables or secrets for production
    const clientId = process.env.QIKINK_CLIENT_ID;
    const clientSecret = process.env.QIKINK_CLIENT_SECRET;

    console.log("CLIENT_ID:", clientId ? "Present" : "Missing");
    console.log("CLIENT_SECRET:", clientSecret ? "Present" : "Missing");

    if (!clientId || !clientSecret) {
      throw new Error("Missing CLIENT_ID or CLIENT_SECRET in environment");
    }

    const response = await fetch("https://api.qikink.com/api/token", {
      method: "POST",
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      },
      body: new URLSearchParams({
        "ClientId": clientId,
        "client_secret": clientSecret,
      }),
    });

    console.log("🌐 Token API Response Status:", response.status);

    if (!response.ok) {
      const errorText = await response.text();
      console.error("❌ Token request failed:", response.status, errorText);
      throw new Error(
          `Token request failed: ${response.status} - ${errorText}`,
      );
    }

    const tokenData = await response.json();
    console.log("✅ Token response received");
    console.log("✅ Access token obtained:",
        tokenData.Accesstoken ? "Present" : "Missing");

    return tokenData.Accesstoken;
  } catch (error) {
    console.error("💥 Error getting access token:", error.message);
    throw error;
  }
}

exports.createPODOrder = onCall(async (request) => {
  console.log("🚀 POD Order Creation Started");

  if (!request.auth || !request.auth.uid) {
    console.error("❌ User not authenticated");
    throw new HttpsError("unauthenticated", "User must be authenticated");
  }

  const authenticatedUserId = request.auth.uid;
  console.log("✅ User authenticated:", authenticatedUserId);

  const data = request.data;

  try {
    console.log("📝 Full Input Data:", JSON.stringify(data, null, 2));

    const {
      orderNumber,
      actualOrderNumber,
      qikinkShipping,
      gateway,
      totalOrderValue,
      lineItems,
      shippingAddress,
    } = data || {};

    console.log("🔍 Validating required fields...");
    if (!orderNumber || !actualOrderNumber || !lineItems || !shippingAddress) {
      console.error("❌ Validation failed - Missing required fields");
      console.error("Missing fields:", {
        orderNumber: !orderNumber,
        actualOrderNumber: !actualOrderNumber,
        lineItems: !lineItems,
        shippingAddress: !shippingAddress,
      });
      throw new HttpsError(
          "invalid-argument",
          "Missing required fields: orderNumber, actualOrderNumber",
      );
    }
    console.log("✅ Validation passed");
    console.log("📝 POD Order Number:", orderNumber);
    console.log("📝 Actual Order Number:", actualOrderNumber);

    console.log("🔑 Step 1: Getting access token...");
    const accessToken = await getAccessToken();
    console.log("✅ Access token obtained successfully");

    console.log("📦 Step 2: Preparing POD order payload...");

    const podOrderPayload = {
      order_number: orderNumber,
      qikink_shipping: qikinkShipping || 1,
      gateway: gateway || "Prepaid",
      total_order_value: parseFloat(totalOrderValue) || 0,
      line_items: lineItems.map((item) => ({
        search_from_my_products: 1,
        quantity: parseInt(item.quantity) || 1,
        price: parseFloat(totalOrderValue) || 0,
        sku: item.sku,

      })),
      shipping_address: {
        first_name: shippingAddress.firstName || "",
        last_name: shippingAddress.lastName || "",
        address1: shippingAddress.address1 || "",
        address2: shippingAddress.address2 || "",
        phone: shippingAddress.phone || "",
        email: shippingAddress.email || "sgdeep99@gmail.com",
        city: shippingAddress.city || "",
        zip: parseInt(shippingAddress.zip) || 0,
        province: shippingAddress.province || "",
        country_code: shippingAddress.countryCode || "IN",
      },
    };

    console.log("🌐 Step 3: Creating POD order...");

    const clientId = process.env.QIKINK_CLIENT_ID;
    const response = await fetch(
        "https://api.qikink.com/api/order/create",
        {
          method: "POST",
          headers: {
            "ClientId": clientId,
            "Accesstoken": accessToken,
            "Content-Type": "application/json",
          },
          body: JSON.stringify(podOrderPayload),
        },
    );

    console.log("🌐 POD Order API Response Status:", response.status);

    if (!response.ok) {
      const errorText = await response.text();
      console.error("❌ POD order creation failed:", response.status);
      console.error("❌ Error response:", errorText);
      throw new Error(
          `POD order creation failed: ${response.status} - ${errorText}`,
      );
    }

    const responseData = await response.json();
    console.log("✅ POD order created successfully");

    console.log("💾 Step 4: Finding and updating existing order in Firestore..");

    // Query to find the order by orderNumber
    const ordersQuery = admin
        .firestore()
        .collection("orders")
        .where("orderNumber", "==", actualOrderNumber)
        .limit(1);

    const querySnapshot = await ordersQuery.get();

    if (querySnapshot.empty) {
      console.error("❌ Order not found with orderNumber:", actualOrderNumber);
      throw new HttpsError(
          "not-found",
          `Order not found with orderNumber: ${actualOrderNumber}`,
      );
    }

    // Get the first (and should be only) matching document
    const orderDoc = querySnapshot.docs[0];
    console.log("✅ Found order document with ID:", orderDoc.id);

    // Update the order document
    await orderDoc.ref.set({
      placed_on_POD: true,
      pod_order_id: responseData.order_id || null,
      pod_created_at: admin.firestore.FieldValue.serverTimestamp(),
      pod_api_response: responseData,
    }, {merge: true});

    console.log("✅ Order document updated with placed_on_POD field");

    const successResponse = {
      success: true,
      message: "POD order created successfully",
      pod_order_id: responseData.order_id,
      order_number: orderNumber,
      actual_order_number: actualOrderNumber,
      status: responseData.status,
      updated_order_doc_id: orderDoc.id,
      data: responseData,
    };

    console.log("🎉 Function completed successfully");
    return successResponse;
  } catch (error) {
    console.error("💥 Error in createPODOrder:", error.message);
    console.error("💥 Error type:", error.constructor.name);

    if (error instanceof HttpsError) {
      throw error;
    } else {
      throw new HttpsError(
          "internal",
          `Internal error: ${error.message}`,
          {originalError: error.message},
      );
    }
  }
});

exports.getQikinkOrders = onCall(async (data, context) => {
  try {
    console.log("🚀 Fetching Qikink orders...");

    // Get access token
    const accessToken = await getAccessToken();

    // Extract optional parameters
    const {pageNo, fromDate, toDate, orderId} = data || {};

    // Build query parameters
    const params = new URLSearchParams();
    if (pageNo) params.append("page_no", pageNo.toString());
    if (fromDate) params.append("from_date", fromDate);
    if (toDate) params.append("to_date", toDate);
    if (orderId) params.append("id", orderId.toString());

    const queryString = params.toString();
    const apiUrl = `https://api.qikink.com/api/order${queryString ? `?${queryString}` : ""}`;

    console.log("📡 API URL:", apiUrl);

    // Make API call to fetch orders
    const response = await fetch(apiUrl, {
      method: "GET",
      headers: {
        "ClientId": process.env.QIKINK_CLIENT_ID,
        "Accesstoken": accessToken,
      },
    });

    console.log("🌐 Orders API Response Status:", response.status);

    if (!response.ok) {
      const errorData = await response.json().catch(() => ({}));
      throw new HttpsError(
          "failed-precondition",
          `Failed : ${response.status} - ${JSON.stringify(errorData)}`,
      );
    }

    const ordersData = await response.json();
    console.log("✅Orders fetched successfully.Count:", ordersData.length || 0);

    return {
      success: true,
      orders: ordersData,
      totalCount: ordersData.length || 0,
    };
  } catch (error) {
    console.log("💥 Error in getQikinkOrders:", error.message);
    throw new HttpsError("internal", error.message);
  }
});
