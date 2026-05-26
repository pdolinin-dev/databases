/*
 * Задача 1
 */
with customer_bookings as (
    select 
        c.id_customer,
        c.name,
        c.email,
        c.phone,
        count(distinct b.id_booking) as total_bookings,
        count(distinct h.id_hotel) as num_different_hotels,
        string_agg(distinct h.name, ', ' order by h.name) as hotel_list,
        round(avg((b.check_out_date - b.check_in_date))::numeric, 2) as avg_stay_duration
    from customer c
    join booking b on c.id_customer = b.id_customer
    join room r on b.id_room = r.id_room
    join hotel h on r.id_hotel = h.id_hotel
    group by c.id_customer, c.name, c.email, c.phone
)
select 
    name,
    email,
    phone,
    total_bookings,
    hotel_list,
    avg_stay_duration
from customer_bookings
where total_bookings > 2 and num_different_hotels > 1
order by total_bookings desc;

/*
 * Задача 2
 */
with booking_costs as (
    select 
        b.id_customer,
        b.id_booking,
        r.price * (b.check_out_date - b.check_in_date) as booking_cost,
        h.id_hotel
    from booking b
    join room r on b.id_room = r.id_room
    join hotel h on r.id_hotel = h.id_hotel
),
customer_stats as (
    select 
        c.id_customer,
        c.name,
        count(distinct bc.id_booking) as total_bookings,
        count(distinct bc.id_hotel) as num_different_hotels,
        round(sum(bc.booking_cost)::numeric, 2) as total_spent
    from customer c
    join booking_costs bc on c.id_customer = bc.id_customer
    group by c.id_customer, c.name
)
select 
    id_customer,
    name,
    total_bookings,
    total_spent,
    num_different_hotels
from customer_stats
where total_bookings > 2 
    and num_different_hotels > 1 
    and total_spent > 500
order by total_spent asc;

/*
 * Задача 3
 */
with hotel_avg_price as (
    select 
        h.id_hotel,
        h.name as hotel_name,
        avg(r.price) as avg_price
    from hotel h
    left join room r on h.id_hotel = r.id_hotel
    group by h.id_hotel, h.name
),
hotel_category as (
    select 
        id_hotel,
        hotel_name,
        avg_price,
        case 
            when avg_price < 175 then 'дешевый'
            when avg_price between 175 and 300 then 'средний'
            when avg_price > 300 then 'дорогой'
        end as hotel_type
    from hotel_avg_price
),
customer_hotels as (
    select 
        c.id_customer,
        c.name,
        hc.id_hotel,
        hc.hotel_name,
        hc.hotel_type
    from customer c
    inner join booking b on c.id_customer = b.id_customer
    inner join room r on b.id_room = r.id_room
    inner join hotel_category hc on r.id_hotel = hc.id_hotel
),
customer_preference as (
    select 
        id_customer,
        name,
        case 
            when max(case when hotel_type = 'дорогой' then 1 else 0 end) = 1 then 'дорогой'
            when max(case when hotel_type = 'средний' then 1 else 0 end) = 1 then 'средний'
            when max(case when hotel_type = 'дешевый' then 1 else 0 end) = 1 then 'дешевый'
        end as preferred_hotel_type
    from customer_hotels
    group by id_customer, name
),
customer_visited_hotels as (
    select 
        id_customer,
        string_agg(distinct hotel_name, ', ' order by hotel_name) as visited_hotels
    from customer_hotels
    group by id_customer
)
select 
    cp.id_customer,
    cp.name,
    cp.preferred_hotel_type,
    cvh.visited_hotels
from customer_preference cp
left join customer_visited_hotels cvh on cp.id_customer = cvh.id_customer
order by 
    case 
        when cp.preferred_hotel_type = 'дешевый' then 1
        when cp.preferred_hotel_type = 'средний' then 2
        when cp.preferred_hotel_type = 'дорогой' then 3
    end,
    cp.name;