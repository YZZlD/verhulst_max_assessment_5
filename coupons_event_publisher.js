const { KinesisClient, PutRecordCommand } = require("@aws-sdk/client-kinesis");

const kinesisClient = new KinesisClient({
  region: process.env.AWS_REGION || "us-east-1",
  ...(process.env.LOCALSTACK_HOSTNAME && {
    endpoint: `http://${process.env.LOCALSTACK_HOSTNAME}:4566`,
  }),
});

exports.handler = async (event) => {
  try {
    const rawBody = typeof event.body === "string" ? JSON.parse(event.body) : (event.body || event);
    const streamName = process.env.STREAM_NAME || "coupons";

    // Aligns with t5_sample_stream_message.json structure; adjust field mapping if your sample uses different keys
    const messagePayload = {
      couponId: rawBody.couponId || rawBody.id || rawBody.code,
      code: rawBody.code || rawBody.couponCode,
      discount: rawBody.discount,
      status: rawBody.status || "CREATED",
      timestamp: rawBody.timestamp || new Date().toISOString(),
      ...rawBody,
    };

    const partitionKey = String(
      messagePayload.couponId || messagePayload.code || "default-partition"
    );

    const command = new PutRecordCommand({
      StreamName: streamName,
      PartitionKey: partitionKey,
      Data: Buffer.from(JSON.stringify(messagePayload)),
    });

    const response = await kinesisClient.send(command);

    return {
      statusCode: 200,
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        message: "Published event to Kinesis stream",
        streamName,
        shardId: response.ShardId,
        sequenceNumber: response.SequenceNumber,
      }),
    };
  } catch (error) {
    console.error("Failed to publish event to Kinesis:", error);
    return {
      statusCode: 500,
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        message: "Error publishing event",
        error: error.message,
      }),
    };
  }
};