# SQS -> order-processor. Falhas parciais devolvem apenas as mensagens com erro;
# após 3 recebimentos a mensagem segue para a DLQ.
resource "aws_lambda_event_source_mapping" "order_events" {
  event_source_arn        = aws_sqs_queue.order_events.arn
  function_name           = aws_lambda_function.order_processor.arn
  batch_size              = 10
  function_response_types = ["ReportBatchItemFailures"]
}
