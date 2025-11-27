create table stg_pan_numbers_dataset(
	pan_number	text
);

select * from stg_pan_numbers_dataset;

select * from stg_pan_numbers_dataset where pan_number is null

select pan_number,count(1) from stg_pan_numbers_dataset group by pan_number having count(1) > 1;

select * from stg_pan_numbers_dataset where pan_number <> trim(pan_number);

select * from stg_pan_numbers_dataset where pan_number <> upper(pan_number);

select distinct upper(trim(pan_number)) as pan_number
from stg_pan_numbers_dataset
where pan_number is not null
and trim(pan_number) <> '';

-- function RTBRQ3916Q
create or replace function check_aje_value(p_str text)  
returns boolean
language plpgsql
as $$
begin
	for i in 1 .. (length(p_str) - 1)
	loop
		if substring(p_str, i , 1) = substring(p_str, i+1 , 1)
		then
			return true;
		end if;		
	end loop;
	return false;
end;
$$

select check_aje_value('RTBRQ3916Q');

-- function to check if there is squential character are used (ABCDE)
create or replace function check_sequence(p_str text)  
returns boolean
language plpgsql
as $$
begin
	for i in 1 .. (length(p_str) - 1)
	loop
		if ascii(substring(p_str,i+1,1)) - ascii(substring(p_str,i,1)) <> 1
		then 
			return false;
		end if;
	end loop;
	return true;
end;
$$

select check_sequence('abcde');

select ascii('A');

select * from stg_pan_numbers_dataset
where pan_number ~ '^[A-Z]{5}[0-9]{4}[A-Z]$'


-- after cleaning,validating,syntax check,formatting we get this data
create or replace view vw_valid_invalid_view
as
with cleanedData as 
	(select distinct upper(trim(pan_number)) as pan_number
	from stg_pan_numbers_dataset
	where pan_number is not null
	and trim(pan_number) <> ''),	
clean_valid_pan as (
	select * from cleanedData
	where check_aje_value(pan_number) = false
	and check_sequence(substring(pan_number,1,5)) = false
	and check_sequence(substring(pan_number,6,4)) = false
	and pan_number ~ '^[A-Z]{5}[0-9]{4}[A-Z]$'
	)
-- select * from clean_valid_pan
select cleaned.pan_number,
	case when vld.pan_number is not null 
			then 'Valid Pan'
			else 'Invalid Pan'
	end as status
from cleanedData cleaned
left join clean_valid_pan vld on vld.pan_number = cleaned.pan_number;


select * from vw_valid_invalid_view;
select * from stg_pan_numbers_dataset;

with cte as
	(select
		(select count(*) from stg_pan_numbers_dataset) as total_processed_data,
		count(*) filter(where status = 'Valid Pan') as total_valid_pan,
		count(*) filter(where status = 'Invalid Pan') as total_invalid_pan
	from vw_valid_invalid_view)
	select total_processed_data,total_valid_pan,total_invalid_pan
	,(total_processed_data - total_valid_pan - total_invalid_pan) as total_missing_values
from cte;

-- as $$ 
	-- begin 
		-- end of processing database sayonara
	-- end;	
-- $$
