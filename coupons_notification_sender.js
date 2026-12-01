const { SNSClient, PublishCommand } = require("@aws-sdk/client-sns");

const snsClient = new SNSClient({
  region: process.env.AWS_REGION || "us-east-1",
  ...(process.env.LOCALSTACK_HOSTNAME && {
    endpoint: `http://${process.env.LOCALSTACK_HOSTNAME}:4566`,
  }),
});

function formatNotificationMessage(payload) {
  // Mirrors typical t5_sample_notification_message.txt formatting; refine template placeholders to match your sample file
  const code = payload.code || payload.couponCode || "N/A";
  const discount = payload.discount !== undefined ? payload.discount : "N/A";
  const recipient = payload.email || payload.recipient || "N/A";
  const details = payload.message || payload.description || "";

  return [
    "Coupon Notification",
    "-------------------",
    `Coupon Code: ${code}`,
    `Discount: ${discount}`,
    `Recipient: ${recipient}`,
    details ? `Details: ${details}` : null,
  ]
    .filter(Boolean)
    .join("\n");
}

exports.handler = async (event) => {
  try {
    const rawBody = typeof event.body === "string" ? JSON.parse(event.body) : (event.body || event);
    const topicArn =
      process.env.TOPIC_ARN ||
      `arn:aws:sns:${process.env.AWS_REGION || "us-east-1"}:000000000000:coupons`;

    const messageText =
      typeof rawBody.notificationMessage === "string"
        ? rawBody.notificationMessage
        : formatNotificationMessage(rawBody);

    const command = new PublishCommand({
      TopicArn: topicArn,
      Subject: rawBody.subject || "Coupon Notification",
      Message: messageText,
    });

    const response = await snsClient.send(command);

    return {
      statusCode: 200,
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        message: "Published notification to SNS topic",
        topicArn,
        messageId: response.MessageId,
      }),
    };
  } catch (error) {
    console.error("Failed to publish notification to SNS:", error);
    return {
      statusCode: 500,
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        message: "Error sending notification",
        error: error.message,
      }),
    };
  }
};