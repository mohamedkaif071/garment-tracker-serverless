import json
import os

import boto3

# The table name comes from Terraform through an environment variable
table = boto3.resource("dynamodb").Table(os.environ["TABLE_NAME"])


def reply(code, body):
    return {
        "statusCode": code,
        "headers": {
            "Content-Type": "application/json",
            "Access-Control-Allow-Origin": "*",
        },
        "body": json.dumps(body, default=int),
    }


def lambda_handler(event, context):
    method = event.get("requestContext", {}).get("http", {}).get("method", "GET")

    if method == "POST":
        data = json.loads(event.get("body") or "{}")
        if not data.get("order_id"):
            return reply(400, {"error": "order_id is required"})
        table.put_item(Item={
            "order_id": data["order_id"],
            "customer": data.get("customer", ""),
            "stage": data.get("stage", "Cutting"),
            "quantity": int(data.get("quantity", 0)),
        })
        return reply(200, {"saved": data["order_id"]})

    items = table.scan()["Items"]
    return reply(200, items)
