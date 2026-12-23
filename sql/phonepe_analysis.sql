create database phonepe_analytics;
use phonepe_analytics; 

-- Table Creation
create table state_transactions(
Year INT not null,
Quarter tinyint not null,
State varchar(100) not null,
TransactionType varchar(20) not null,
TransactionCount bigint not null,
TransactionAmount decimal (24,2) not null,

primary key (Year,Quarter,State,TransactionType),

check(Quarter between 1 and 4),
check(TransactionCount >= 0),
check(TransactionAmount >= 0)
);

-- Data Verification
select * from state_transactions;
select Count(*) as total_rows
from state_transactions;
select *
from state_transactions
order by year,quarter,state 
limit 10;

select
    min(Year) AS first_year,
    max(Year) AS last_year,
	count(DISTINCT State) as number_of_states,
    sum(TransactionCount) as total_transactions
from state_transactions;

-- Data Analysis
	-- Business Questions
		-- How do transactions volume and value change year by year?
        
select year, sum(TransactionCount) as TotalTransactions, round(sum(transactionamount/10000000),2) as TransactionAmount_crores
from state_transactions
group by year
order by year;

-- how many quarters of data are available for each year?

select
    year,
    count(distinct quarter) as quarters_available,
    min(quarter) as first_quarter,
    max(quarter) as last_quarter
from state_transactions
group by year
order by year;


-- how much does transaction volume grow or decline each quarter?

with quarterly_transactions as (
    select
        year,
        quarter,
        sum(transactioncount) as total_transactions
    from state_transactions
    group by year, quarter
),
quarterly_growth as (
    select
        year,
        quarter,
        total_transactions,
        lag(total_transactions) over (
            order by year, quarter
        ) as previous_quarter_transactions
    from quarterly_transactions
)
select
    year,
    quarter,
    total_transactions,
    previous_quarter_transactions,
    round(
        (total_transactions - previous_quarter_transactions)
        / nullif(previous_quarter_transactions, 0) * 100,
        2
    ) as qoq_growth_percent
from quarterly_growth
order by year, quarter;



-- which states have the highest recorded transaction counts?

select
    state,
    sum(transactioncount) as total_transactions,
    round(sum(transactionamount) / 10000000, 2) as transaction_amount_crores
from state_transactions
group by state
order by total_transactions desc
limit 10;



-- which states have the fastest year-over-year transaction growth in q2?

with state_quarterly_transactions as (
    select
        year,
        quarter,
        state,
        sum(transactioncount) as total_transactions
    from state_transactions
    group by year, quarter, state
),
q2_state_growth as (
    select
        year,
        state,
        total_transactions,
        lag(total_transactions) over (
            partition by state
            order by year
        ) as previous_year_transactions
    from state_quarterly_transactions
    where quarter = 2
)
select
    year,
    state,
    total_transactions,
    previous_year_transactions,
    round(
        (total_transactions - previous_year_transactions)
        / nullif(previous_year_transactions, 0) * 100,
        2
    ) as yoy_growth_percent
from q2_state_growth
where previous_year_transactions is not null
order by yoy_growth_percent desc;

-- which states have the fastest annual transaction growth?
with annual_transactions as (
    select
        year,
        state,
        sum(transactioncount) as total_transactions
    from state_transactions
    where year between 2018 and 2025
    group by year, state
),
annual_growth as (
    select
        year,
        state,
        total_transactions,
        lag(total_transactions) over (
            partition by state
            order by year
        ) as previous_year_transactions
    from annual_transactions
)
select
    year,
    state,
    total_transactions,
    previous_year_transactions,
    round(
        (total_transactions - previous_year_transactions)
        / nullif(previous_year_transactions, 0) * 100,
        2
    ) as yoy_growth_percent
from annual_growth
where previous_year_transactions is not null
order by year, yoy_growth_percent desc;


-- what percentage of recorded transaction activity comes from each state?

with state_totals as (
    select
        state,
        sum(transactioncount) as total_transactions
    from state_transactions
    where year between 2018 and 2025
    group by state
)
select
    state,
    total_transactions,
    round(
        total_transactions * 100.0
        / nullif(sum(total_transactions) over (), 0),
        2
    ) as transaction_share_percent
from state_totals
order by transaction_share_percent desc;

-- which states have the highest and lowest annual transaction growth?

with annual_transactions as (
    select
        year,
        state,
        sum(transactioncount) as total_transactions
    from state_transactions
    where year between 2018 and 2025
    group by year, state
),
annual_growth as (
    select
        year,
        state,
        total_transactions,
        lag(total_transactions) over (
            partition by state
            order by year
        ) as previous_year_transactions
    from annual_transactions
),
growth_results as (
    select
        year,
        state,
        total_transactions,
        previous_year_transactions,
        round(
            (total_transactions - previous_year_transactions)
            / nullif(previous_year_transactions, 0) * 100,
            2
        ) as yoy_growth_percent
    from annual_growth
)
select *
from growth_results
where previous_year_transactions is not null
order by year, yoy_growth_percent desc;


-- which 3 states have the fastest transaction growth each year?

with annual_transactions as (
    select
        year,
        state,
        sum(transactioncount) as total_transactions
    from state_transactions
    where year between 2018 and 2025
    group by year, state
),
annual_growth as (
    select
        year,
        state,
        total_transactions,
        lag(total_transactions) over (
            partition by state
            order by year
        ) as previous_year_transactions
    from annual_transactions
),
growth_results as (
    select
        year,
        state,
        round(
            (total_transactions - previous_year_transactions)
            / nullif(previous_year_transactions, 0) * 100,
            2
        ) as yoy_growth_percent
    from annual_growth
    where previous_year_transactions is not null
),
ranked_growth as (
    select
        year,
        state,
        yoy_growth_percent,
        row_number() over (
            partition by year
            order by yoy_growth_percent desc
        ) as growth_rank
    from growth_results
)
select
    year,
    state,
    yoy_growth_percent,
    growth_rank
from ranked_growth
where growth_rank <= 3
order by year, growth_rank;


-- which quarters record the highest transaction activity?

select
    quarter,
    sum(transactioncount) as total_transactions,
    round(sum(transactionamount) / 10000000, 2) as transaction_amount_crores
from state_transactions
where year between 2018 and 2025
group by quarter
order by total_transactions desc;


-- what is the average transaction count for each quarter?

with quarterly_totals as (
    select
        year,
        quarter,
        sum(transactioncount) as total_transactions
    from state_transactions
    where year between 2018 and 2025
    group by year, quarter
)
select
    quarter,
    round(avg(total_transactions), 0) as average_transactions,
    round(max(total_transactions), 0) as highest_transactions,
    round(min(total_transactions), 0) as lowest_transactions
from quarterly_totals
group by quarter
order by average_transactions desc;


-- how has transaction activity changed year by year in each state?

with annual_state_transactions as (
    select
        year,
        state,
        sum(transactioncount) as total_transactions
    from state_transactions
    where year between 2018 and 2025
    group by year, state
),
state_growth as (
    select
        year,
        state,
        total_transactions,
        lag(total_transactions) over (
            partition by state
            order by year
        ) as previous_year_transactions
    from annual_state_transactions
)
select
    year,
    state,
    total_transactions,
    previous_year_transactions,
    total_transactions - previous_year_transactions as transaction_change,
    round(
        (total_transactions - previous_year_transactions)
        / nullif(previous_year_transactions, 0) * 100,
        2
    ) as yoy_growth_percent
from state_growth
order by state, year;


-- which states have the highest average transaction value?

select
    state,
    sum(transactioncount) as total_transactions,
    round(sum(transactionamount) / 10000000, 2) as total_amount_crores,
    round(
        sum(transactionamount) / nullif(sum(transactioncount), 0),
        2
    ) as average_transaction_value
from state_transactions
where year between 2018 and 2025
group by state
order by average_transaction_value desc;


-- what percentage of total transaction value comes from each state?

with state_amounts as (
    select
        state,
        sum(transactionamount) as total_transaction_amount
    from state_transactions
    where year between 2018 and 2025
    group by state
)
select
    state,
    round(total_transaction_amount / 10000000, 2) as transaction_amount_crores,
    round(
        total_transaction_amount * 100.0
        / nullif(sum(total_transaction_amount) over (), 0),
        2
    ) as transaction_value_share_percent
from state_amounts
order by transaction_value_share_percent desc;


-- which transaction types contribute the most to total transaction activity?

with transaction_type_totals as (
    select
        transactiontype,
        sum(transactioncount) as total_transactions,
        sum(transactionamount) as total_amount
    from state_transactions
    where year between 2018 and 2025
    group by transactiontype
)
select
    transactiontype,
    total_transactions,
    round(total_amount / 10000000, 2) as transaction_amount_crores,
    round(
        total_transactions * 100.0
        / nullif(sum(total_transactions) over (), 0),
        2
    ) as transaction_count_share_percent
from transaction_type_totals
order by total_transactions desc;


-- which transaction categories are available in the dataset?

select
    transactiontype,
    count(*) as total_records,
    sum(transactioncount) as total_transactions,
    round(sum(transactionamount) / 10000000, 2) as transaction_amount_crores
from state_transactions
group by transactiontype
order by total_transactions desc;


-- how many annual records are available for each state?

select
    state,
    count(distinct year) as years_available,
    min(year) as first_year,
    max(year) as latest_year
from state_transactions
where year between 2018 and 2025
group by state
order by years_available asc, state;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT Category) AS total_categories,
    MIN(Year) AS first_year,
    MAX(Year) AS last_year
FROM transaction_categories;

SELECT
    Category,
    COUNT(*) AS records,
    SUM(TransactionCount) AS total_transactions
FROM transaction_categories
GROUP BY Category
ORDER BY total_transactions DESC;
