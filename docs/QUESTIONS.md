# Business questions for Part 2

These match the new Part 1 design packet. Write SQL answers in `sql/queries.sql`.
For every answer, include the question, SQL, a brief explanation, and result evidence.

## 1

List all showtimes for Dune: Part Two on December 5, 2026, ordered by start time.

## 2

Show daily ticket revenue for December 2026, ordered by show date. Revenue is attributed to the show date, not the purchase timestamp.

## 3

Show the three most attended showtimes by tickets sold. Include movie titles and use showtime_id to break ties.

## 4

List movies with total ticket revenue above $20.

## 5

List customers whose total ticket spending is above the average total ticket spending of customers who have purchased at least one ticket. Exclude guest tickets from that average.

## 6

Using a Common Table Expression, compute total ticket and concession spending per registered customer and show the top five. Use customer_id to break ties.

## 7

Rank movies by ticket revenue within each genre using RANK(). A movie with multiple genres participates in each genre ranking.

## 8

Show daily ticket revenue and its running total for December 2026, ordered by show date. Include dates with ticket revenue; do not include other months.

## 9

List registered customers who bought tickets but have never made a concession purchase.

## 10

List every showtime and any matching ticket customer_id, including showtimes with no tickets. A guest ticket has a NULL customer_id; include ticket_id so it can be distinguished from an unsold showtime.

## 11

Reconcile registered customers and concession sales, including customers with no sales and guest sales with no registered customer. Show customer_id and sale_id.

## 12

Classify each showtime by occupancy: Empty = 0 tickets; Low = more than 0 but below 40%; Moderate = 40% to below 75%; High = 75% to below 100%; Sold Out = 100%. Show tickets sold and capacity.

## 13

Find customers whose email uses gmail.com or whose last name starts with J. Match without regard to letter case and handle missing emails.

## 14

Count weekday versus weekend showtimes in December 2026 using EXTRACT(DOW FROM show_date). Saturday and Sunday are weekend days.

## 15

Increase ticket_price by 10% for weekend showtimes in December 2026, rounding to two decimal places. Preview the affected rows, perform the UPDATE with a WHERE clause inside a transaction, verify the changed rows, and ROLLBACK to preserve the original data. Historical tickets.price_paid must remain unchanged.

