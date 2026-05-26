/*
 * задача 1
 */
select
	c.name as car_name,
	cl.class,
	round(avg(r.position), 2) as avg_position,
	count(r.race) as num_races
from
	cars c
	join classes cl on c.class = cl.class
	join results r on c.name = r.car
group by
	c.name,
	cl.class
having
	avg(r.position) = (
		select
			min(avg_pos)
		from
			(
				select
					avg(r2.position) as avg_pos
				from
					cars c2
					join results r2 on c2.name = r2.car
				where
					c2.class = cl.class
				group by
					c2.name
			) as subquery
	)
order by
	avg_position asc;

/*
 * задача 2
 */
select
	c.name as car_name,
	cl.class,
	round(avg(r.position), 2) as avg_position,
	count(r.race) as num_races,
	cl.country
from
	cars c
	join classes cl on c.class = cl.class
	join results r on c.name = r.car
group by
	c.name,
	cl.class,
	cl.country
order by
	avg_position asc,
	c.name asc
limit
	1;

/*
 * задача 3
 */
with
	class_avg_position as (
		select
			cl.class,
			cl.country,
			round(avg(r.position), 2) as class_avg_position,
			count(distinct r.race) as total_races_in_class
		from
			classes cl
			join cars c on cl.class = c.class
			join results r on c.name = r.car
		group by
			cl.class,
			cl.country
	),
	min_class_avg as (
		select
			min(class_avg_position) as min_avg_pos
		from
			class_avg_position
	),
	best_classes as (
		select
			cap.*
		from
			class_avg_position cap
			join min_class_avg mca on cap.class_avg_position = mca.min_avg_pos
	)
select
	c.name as car_name,
	bc.class,
	round(avg(r.position), 2) as avg_position,
	count(r.race) as num_races,
	bc.country,
	bc.total_races_in_class
from
	cars c
	join best_classes bc on c.class = bc.class
	join results r on c.name = r.car
group by
	c.name,
	bc.class,
	bc.country,
	bc.total_races_in_class
order by
	bc.class asc,
	avg_position asc,
	c.name asc;

/*
 * задача 4
 */
with
	car_avg_position as (
		select
			c.name as car_name,
			c.class,
			cl.country,
			round(avg(r.position), 2) as car_avg_position,
			count(r.race) as num_races
		from
			cars c
			join classes cl on c.class = cl.class
			join results r on c.name = r.car
		group by
			c.name,
			c.class,
			cl.country
	),
	class_avg_position as (
		select
			c.class,
			round(avg(r.position), 2) as class_avg_position,
			count(distinct c.name) as num_cars_in_class
		from
			cars c
			join results r on c.name = r.car
		group by
			c.class
	)
select
	cap.car_name,
	cap.class,
	cap.car_avg_position,
	cap.num_races,
	cap.country
from
	car_avg_position cap
	join class_avg_position clap on cap.class = clap.class
where
	cap.car_avg_position < clap.class_avg_position
	and clap.num_cars_in_class >= 2
order by
	cap.class asc,
	cap.car_avg_position asc;

/*
 * задача 5
 */
with
	car_avg_position as (
		select
			c.name as car_name,
			c.class,
			cl.country,
			round(avg(r.position), 2) as car_avg_position,
			count(r.race) as num_races
		from
			cars c
			join classes cl on c.class = cl.class
			join results r on c.name = r.car
		group by
			c.name,
			c.class,
			cl.country
	),
	low_position_cars as (
		select
			class,
			country,
			count(*) as count_low_position_cars
		from
			car_avg_position
		where
			car_avg_position > 3.0
		group by
			class,
			country
	),
	max_low_position_count as (
		select
			max(count_low_position_cars) as max_count
		from
			low_position_cars
	),
	best_classes as (
		select
			lpc.*
		from
			low_position_cars lpc
			join max_low_position_count mlpc on lpc.count_low_position_cars = mlpc.max_count
	),
	class_total_races as (
		select
			c.class,
			count(distinct r.race) as total_races_in_class
		from
			cars c
			join results r on c.name = r.car
		group by
			c.class
	)
select
	cap.car_name,
	cap.class,
	cap.car_avg_position,
	cap.num_races,
	cap.country,
	ctr.total_races_in_class
from
	car_avg_position cap
	join best_classes bc on cap.class = bc.class
	join class_total_races ctr on cap.class = ctr.class
where
	cap.car_avg_position > 3.0
order by
	bc.count_low_position_cars asc;