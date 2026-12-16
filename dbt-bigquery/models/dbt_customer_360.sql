with orders as (
  select
    cast(user_id as string) as user_id,
    count(distinct order_id) as order_count,
    sum(basket_total) as lifetime_revenue,
    sum(profit) as lifetime_profit,
    min(order_date) as first_order_date,
    max(order_date) as last_order_date
  from {{ ref('orders') }}
  group by 1
),

support as (
  select
    cast(orders.user_id as string) as user_id,
    count(distinct requests.request_id) as support_ticket_count,
    avg(requests.feedback_rating) as avg_feedback_rating
  from {{ ref('support_requests') }} as requests
    left join {{ ref('orders') }} as orders
      on requests.order_id = orders.order_id
  group by 1
)

select
  cast(users.user_id as string) as user_id,
  users.email,
  users.browser,
  users.created_date,
  json_extract_scalar(users.shipping_address, '$.country') as shipping_country,
  coalesce(orders.order_count, 0) as order_count,
  coalesce(orders.lifetime_revenue, 0) as lifetime_revenue,
  coalesce(orders.lifetime_profit, 0) as lifetime_profit,
  orders.first_order_date,
  orders.last_order_date,
  coalesce(support.support_ticket_count, 0) as support_ticket_count,
  support.avg_feedback_rating,
  case
    when coalesce(orders.order_count, 0) = 0 then 'No orders'
    when orders.order_count = 1 then 'One-time'
    else 'Repeat'
  end as customer_segment

from {{ ref('users') }} as users
  left join orders on cast(users.user_id as string) = orders.user_id
  left join support on cast(users.user_id as string) = support.user_id
