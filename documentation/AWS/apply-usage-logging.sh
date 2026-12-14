#!/usr/bin/env bash
# Enables logging on resources not owned by usage-logging.yaml. Run AFTER the stack is deployed.
# DRAFT: review, then run with AWS_PROFILE=cas-dhc.
set -euo pipefail
R=us-east-1; BUCKET=gaddel-usage-logs-385982638687
API=50fnejdk87; STAGE=opensearch-api-test
LOG_ARN="arn:aws:logs:$R:385982638687:log-group:/gaddel/apigw/opensearch-api/access"
FORMAT='{"requestId":"$context.requestId","ip":"$context.identity.sourceIp","requestTime":"$context.requestTimeEpoch","method":"$context.httpMethod","path":"$context.path","resourcePath":"$context.resourcePath","status":"$context.status","responseLength":"$context.responseLength","latency":"$context.responseLatency","integrationLatency":"$context.integrationLatency","userAgent":"$context.identity.userAgent"}'

# 1. ALB access logs (legacy ECS Srophe sites)
aws elbv2 modify-load-balancer-attributes --region $R \
  --load-balancer-arn arn:aws:elasticloadbalancing:$R:385982638687:loadbalancer/app/Divinity-Srophe-ALB/aeeba3de78184294 \
  --attributes Key=access_logs.s3.enabled,Value=true Key=access_logs.s3.bucket,Value=$BUCKET Key=access_logs.s3.prefix,Value=alb

# 2. API Gateway (REST access logs cannot capture query strings; search terms must be logged by the Lambdas)
# API Gateway access logs + detailed metrics
aws apigateway update-stage --region $R --rest-api-id $API --stage-name $STAGE --patch-operations \
  op=replace,path=/accessLogSettings/destinationArn,value=$LOG_ARN \
  "op=replace,path=/accessLogSettings/format,value=$FORMAT" \
  op=replace,path=/*/*/metrics/enabled,value=true

# 3. CloudFront additional (per-distribution) metrics
for id in E39SYIEQIENS8U E254E89G1FZS03 E1MGY3FV31OZQ1 E1XZDXIRZ5944N EVTI8USWUK87Y E2EEETHBW0A4TB E2SKN9GUI0VAVF E1HVBPZZU7VVGQ E3DXER72Y00H9P; do
  aws cloudfront create-monitoring-subscription --distribution-id $id \
    --monitoring-subscription RealtimeMetricsSubscriptionConfig={RealtimeMetricsSubscriptionStatus=Enabled}
done
