# The database: one "card" per order, found by its unique order number.
# PAY_PER_REQUEST means no hourly charge; you pay only per read or write.
resource "aws_dynamodb_table" "orders" {
  name         = "${var.project}-orders"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "order_id"

  attribute {
    name = "order_id"
    type = "S"
  }
}
