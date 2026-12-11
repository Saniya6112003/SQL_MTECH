# -*- coding: utf-8 -*-
"""Prose for the report: aim, objectives, theory and result of each tutorial."""

def table(head, rows, widths=None):
    cols = ""
    if widths:
        cols = "<colgroup>" + "".join(f'<col style="width:{w}%">' for w in widths) + "</colgroup>"
    h = "".join(f"<th>{c}</th>" for c in head)
    b = "".join("<tr>" + "".join(f"<td>{c}</td>" for c in r) + "</tr>" for r in rows)
    return f'<table class="dt">{cols}<thead><tr>{h}</tr></thead><tbody>{b}</tbody></table>'


def syntax(text):
    import html
    return f'<pre class="syntax">{html.escape(text)}</pre>'


TUTORIALS = {
1: dict(
 title="SQL: BASIC SELECT COMMANDS AND CREATE TABLE",
 aim="To create a database and its tables in MySQL with suitable data types and constraints, and to practise the basic SELECT statement together with the DDL and DML commands.",
 objectives=[
  "Understand data, data types, DBMS and RDBMS concepts.",
  "Create and drop databases; create tables with PRIMARY KEY, NOT NULL, UNIQUE, DEFAULT, CHECK and FOREIGN KEY constraints.",
  "Retrieve data with SELECT, DISTINCT, column aliases, arithmetic expressions and a WHERE clause.",
  "Modify rows with INSERT, UPDATE and DELETE, and change structure with ALTER, RENAME, TRUNCATE and DROP.",
 ],
 theory=
  "<h4>Data, DBMS and RDBMS</h4><p>Data is a collection of raw facts; a database is an organised collection of related data. "
  "A Database Management System (DBMS) is the software that stores, retrieves and protects that data. A Relational DBMS such as MySQL "
  "stores data in <i>relations</i> (tables) of rows and columns, and links relations through keys: in this tutorial "
  "<code>Employees.dept_id</code> refers to <code>Departments.dept_id</code>.</p>"
  "<h4>Categories of SQL commands</h4>" + table(["Category", "Purpose", "Commands"], [
   ["DDL – Data Definition Language", "Defines or changes the structure of objects", "CREATE, ALTER, RENAME, TRUNCATE, DROP"],
   ["DML – Data Manipulation Language", "Adds, changes or removes rows", "INSERT, UPDATE, DELETE"],
   ["DQL – Data Query Language", "Retrieves data", "SELECT"],
   ["DCL / TCL", "Permissions / transactions", "GRANT, REVOKE / COMMIT, ROLLBACK"]], [32, 38, 30]) +
  "<h4>Data types and constraints used</h4>" + table(["Data type", "Stores", "Constraint", "Rule enforced"], [
   ["INT", "Whole numbers (emp_id)", "PRIMARY KEY", "Unique and not null; identifies a row"],
   ["VARCHAR(n) / CHAR(n)", "Variable / fixed-length text", "NOT NULL", "A value must always be given"],
   ["DECIMAL(p,s)", "Exact numbers (salary)", "UNIQUE", "No two rows share a value"],
   ["DATE", "YYYY-MM-DD (hire_date)", "DEFAULT / CHECK", "Value used when none is given / condition"],
   ["BOOLEAN", "TRUE (1) or FALSE (0)", "FOREIGN KEY", "Value must exist in the parent table"]], [20, 27, 20, 33]),
 result="The database company_hr and its tables were created with all six constraint types, and the basic SELECT, DDL and DML commands were executed successfully on MySQL 8.4. The outputs were verified, and the deliberate error case produced the expected MySQL error.",
),
2: dict(
 title="IMPLEMENTATION OF SELECT, WHERE AND DATE FUNCTIONS",
 aim="To filter data using the WHERE clause with comparison operators and compound search conditions, to restrict output with LIMIT, and to use MySQL date functions.",
 objectives=[
  "Use the comparison operators =, <>, >, <, >= and <= in the WHERE clause.",
  "Combine conditions with AND, OR and NOT, using brackets to control the order.",
  "Extract parts of a date, obtain the current date and time, and add, subtract and compare dates.",
  "Return the top N rows and pages of rows with LIMIT and OFFSET.",
 ],
 theory=
  "<h4>Comparison and logical operators</h4>" + table(["Operator", "Meaning", "Operator", "Meaning"], [
   ["=", "Equal to", "AND", "True only when both conditions are true"],
   ["&lt;&gt; or !=", "Not equal to", "OR", "True when at least one condition is true"],
   ["&gt; , &lt;", "Greater / less than", "NOT", "Reverses a condition"],
   ["&gt;= , &lt;=", "Greater / less or equal", "( )", "Overrides the default order (NOT, AND, OR)"]], [14, 26, 12, 48]) +
  "<p>A comparison with NULL is <i>unknown</i>, so rows whose column is NULL are never returned by =, &lt;&gt;, &lt; or NOT.</p>"
  "<h4>Date functions</h4>" + table(["Function", "Returns", "Function", "Returns"], [
   ["CURDATE(), NOW()", "Current date / date and time", "DATE_ADD(d, INTERVAL n unit)", "Date moved forward"],
   ["YEAR(), MONTH(), DAY()", "Part of a date as a number", "DATE_SUB(d, INTERVAL n unit)", "Date moved backward"],
   ["MONTHNAME(), DAYNAME()", "Name of month / weekday", "DATEDIFF(d1, d2)", "Days between two dates"],
   ["CURTIME()", "Current time", "TIMESTAMPDIFF(unit, d1, d2)", "Difference in YEAR, MONTH, ..."]], [25, 25, 28, 22]),
 result="Rows were filtered with the comparison operators and compound conditions, date values were extracted, calculated and compared with MySQL date functions, and LIMIT/OFFSET returned the required rows. All queries executed successfully.",
),
3: dict(
 title="CONSTRAINTS, LIKE, BETWEEN, LIMIT, COMPARISON OPERATORS AND WILDCARD FILTERS",
 aim="To verify that constraints protect data integrity, to handle NULL values, and to filter data with LIKE wildcards, IN, BETWEEN, LIMIT and comparison operators, together with the conversion functions TO_DATE, TO_CHAR and TO_NUMBER.",
 objectives=[
  "Break each constraint deliberately and read the MySQL error raised.",
  "Test NULL with IS NULL / IS NOT NULL and replace it with IFNULL and COALESCE.",
  "Use the wildcards % and _ with LIKE, and the predicates IN and BETWEEN.",
  "Convert between text, numbers and dates (Oracle TO_DATE, TO_CHAR, TO_NUMBER and their MySQL equivalents).",
 ],
 theory=
  "<h4>Predicates and wildcards</h4>" + table(["Predicate / pattern", "Meaning", "Pattern", "Meaning"], [
   ["IN (v1, v2, ...)", "Value is in the list", "'A%'", "Starts with A"],
   ["BETWEEN a AND b", "a &le; value &le; b (inclusive)", "'%sh%'", "Contains sh"],
   ["IS NULL / IS NOT NULL", "Tests for a missing value", "'_e%'", "Second character is e"],
   ["LIMIT n", "Returns at most n rows", "'_____ %'", "Five characters, then a space"]], [24, 30, 16, 30]) +
  "<h4>NULL handling and conversion functions</h4>" + table(["Function", "Purpose", "Oracle", "MySQL equivalent"], [
   ["IFNULL(a, b)", "b when a is NULL", "TO_DATE", "STR_TO_DATE(text, format)"],
   ["COALESCE(a, b, ...)", "First non-NULL argument", "TO_CHAR", "DATE_FORMAT(date, format)"],
   ["= NULL", "Never true; use IS NULL", "TO_NUMBER", "CAST(text AS UNSIGNED / DECIMAL)"]], [22, 30, 16, 32]) +
  "<p>Format specifiers: %d day, %m month number, %b / %M short / full month name, %Y four-digit year, %D day with suffix, %W weekday name.</p>",
 result="Every invalid INSERT and DELETE was rejected with the correct MySQL error (1048, 1062, 3819, 1452, 1451), confirming that the constraints work. NULL handling, LIKE wildcards, IN, BETWEEN, LIMIT and the conversion functions returned the expected rows.",
),
4: dict(
 title="USAGE OF SINGLE ROW FUNCTIONS",
 aim="To apply single-row number and string functions in SQL queries and to observe how operator precedence affects arithmetic and logical expressions.",
 objectives=[
  "Observe operator precedence with and without brackets in arithmetic and in WHERE conditions.",
  "Use ROUND, TRUNCATE (Oracle TRUNC), FLOOR and CEIL with different parameters.",
  "Use UPPER, LOWER, INSTR, SUBSTR, LTRIM, RTRIM, TRIM, CONCAT, CONCAT_WS, LENGTH, REPLACE and LPAD.",
 ],
 theory=
  "<p>A <b>single-row function</b> works on one row at a time and returns one value for each row, unlike a group function, which returns one value for a group of rows.</p>"
  "<h4>Number functions</h4>" + table(["Function", "Effect", "Example"], [
   ["ROUND(x, d)", "Rounds to d places; a negative d rounds to tens, hundreds, ...", "ROUND(1234.5678, -2) = 1200"],
   ["TRUNCATE(x, d)", "Cuts off digits without rounding (Oracle TRUNC)", "TRUNCATE(45.678, 2) = 45.67"],
   ["FLOOR(x) / CEIL(x)", "Largest integer &le; x / smallest integer &ge; x", "FLOOR(-7.8) = -8, CEIL(-7.2) = -7"]], [22, 48, 30]) +
  "<h4>String functions</h4>" + table(["Function", "Effect", "Function", "Effect"], [
   ["UPPER / LOWER", "Change case", "LTRIM / RTRIM / TRIM", "Remove leading / trailing / both spaces"],
   ["INSTR(s, sub)", "Position of sub in s (0 if absent)", "CONCAT / CONCAT_WS", "Join strings / join with a separator"],
   ["SUBSTR(s, start, len)", "Part of a string", "LENGTH, REPLACE, LPAD", "Length, substitute, left-pad"]], [21, 29, 23, 27]) +
  "<h4>Operator precedence</h4><p>* and / are evaluated before + and -; among logical operators NOT is evaluated first, then AND, then OR. Brackets override the default order.</p>",
 result="Operator precedence was demonstrated with and without brackets, and the number and string functions produced the expected values. All queries were executed successfully and the outputs were verified.",
),
5: dict(
 title="IMPLEMENTATION OF DATE FUNCTIONS AND CONDITIONAL STATEMENTS",
 aim="To solve practical problems with MySQL date functions, to implement conditional logic with CASE, IF, IFNULL and NULLIF, to use BIN, CAST and COALESCE, and to sort results with ORDER BY.",
 objectives=[
  "Compute probation, appraisal and retirement dates, age and experience, and month-end dates.",
  "Classify rows with searched and simple CASE expressions, and make two-way decisions with IF.",
  "Handle NULL with IFNULL, NULLIF and COALESCE; convert values with BIN and CAST.",
  "Sort in ascending and descending order on one or more columns, aliases and column positions.",
 ],
 theory=
  "<h4>Further date functions</h4>" + table(["Function", "Returns", "Function", "Returns"], [
   ["LAST_DAY(d)", "Last date of the month", "EXTRACT(QUARTER FROM d)", "A date part (QUARTER, YEAR, ...)"],
   ["DAYOFWEEK(d)", "1 = Sunday ... 7 = Saturday", "WEEKDAY(d)", "0 = Monday ... 6 = Sunday"],
   ["DAYOFYEAR(d)", "1 to 366", "TIMESTAMPDIFF(YEAR, d1, d2)", "Completed years (age)"]], [20, 28, 28, 24]) +
  "<h4>Conditional and conversion expressions</h4>" + table(["Expression", "Use", "Expression", "Use"], [
   ["CASE WHEN c THEN v ... ELSE v END", "Several conditions, checked in order", "IFNULL(a, b)", "b when a is NULL"],
   ["CASE col WHEN v THEN r ... END", "Compare one column with values", "NULLIF(a, b)", "NULL when a = b, otherwise a"],
   ["IF(condition, a, b)", "Two outcomes", "BIN(n) / CAST(x AS type)", "Binary string / type conversion"]], [29, 26, 20, 25]) +
  "<h4>Syntax</h4>" + syntax("SELECT cols, CASE WHEN cond THEN val ELSE val END AS alias\nFROM table ORDER BY col1 [ASC | DESC], col2 [ASC | DESC];"),
 result="Date functions were used to calculate real HR dates, CASE, IF, IFNULL and NULLIF implemented the required decisions, BIN, CAST and COALESCE converted values, and ORDER BY sorted the results as required. All outputs were verified.",
),
6: dict(
 title="GROUP BY WITH AND WITHOUT HAVING CLAUSE",
 aim="To summarise data with group functions, GROUP BY and HAVING, and to understand the rules that apply to grouped queries.",
 objectives=[
  "Use COUNT, SUM, AVG, MAX and MIN, and observe how they treat NULL values.",
  "Group rows by one column, two columns and an expression.",
  "Filter groups with HAVING, use HAVING without GROUP BY, and combine WHERE, GROUP BY, HAVING and ORDER BY.",
  "Observe errors 1111 and 1055, and fix the second one with GROUP_CONCAT.",
 ],
 theory=
  "<h4>Group (aggregate) functions</h4>" + table(["Function", "Returns", "NULL handling"], [
   ["COUNT(*)", "Number of rows", "Counts every row"],
   ["COUNT(col), COUNT(DISTINCT col)", "Number of (distinct) non-NULL values", "NULLs are skipped"],
   ["SUM, AVG, MAX, MIN", "Total, average, largest, smallest", "NULLs are skipped"]], [34, 38, 28]) +
  "<h4>WHERE vs HAVING</h4><p>WHERE filters individual rows <i>before</i> grouping and cannot contain a group function; HAVING filters whole groups "
  "<i>after</i> aggregation. Every column in the SELECT list must appear in GROUP BY or inside a group function (ONLY_FULL_GROUP_BY).</p>"
  "<h4>Order of clauses</h4>" + syntax("SELECT columns, group_functions FROM table WHERE row_condition\nGROUP BY columns HAVING group_condition ORDER BY columns;"),
 result="Group functions, GROUP BY on one and two columns and on an expression, and HAVING with and without GROUP BY were implemented successfully. The grouped-query restrictions were demonstrated and resolved.",
),
7: dict(
 title="IMPLEMENTATION OF DIFFERENT TYPES OF JOINS IN MYSQL",
 aim="To combine data from several tables using equi, non-equi, natural, inner, outer, cross, self and multi-table joins.",
 objectives=[
  "Understand why joins are needed and how a missing join condition produces a Cartesian product.",
  "Write equi joins with table aliases and with row selection, and non-equi joins with BETWEEN.",
  "Use NATURAL JOIN and JOIN ... USING; LEFT and RIGHT joins; emulate FULL OUTER JOIN.",
  "Use CROSS and SELF joins, joins of four tables, and joins with GROUP BY.",
 ],
 theory=
  table(["Join", "Returns"], [
   ["INNER JOIN (equi join)", "Only rows whose join columns match in both tables"],
   ["NON-EQUI JOIN", "Rows matched with an operator other than =, e.g. BETWEEN"],
   ["NATURAL JOIN / USING", "Equi join on columns with the same name (all / listed ones)"],
   ["LEFT / RIGHT JOIN", "All rows of the left / right table, plus matches (NULL when none)"],
   ["FULL OUTER JOIN", "All rows of both tables; MySQL emulates it with LEFT JOIN UNION RIGHT JOIN"],
   ["CROSS JOIN", "Every row paired with every row (Cartesian product)"],
   ["SELF JOIN", "A table joined with itself using two aliases"]], [30, 70]) +
  "<p><b>Rule for multi-table joins:</b> to join N tables, at least N &minus; 1 join conditions are needed; otherwise every row of one table is paired with every row of another. "
  "Columns that exist in both tables (such as dept_id) must be qualified with a table name or alias.</p>",
 result="All types of joins (equi, non-equi, natural, USING, inner, left, right, full outer, cross, self and four-table joins, with WHERE and GROUP BY) were implemented successfully and the outputs were verified.",
),
8: dict(
 title="DIFFERENT TYPES OF SUBQUERIES AND WINDOW FUNCTIONS",
 aim="To write single-row and multi-row subqueries, subqueries in the SELECT list, FROM clause and DML statements, and to analyse data with window functions.",
 objectives=[
  "Understand the need for subqueries; use single-row subqueries with =, > and < and in HAVING.",
  "Use multi-row subqueries with IN, NOT IN, ANY and ALL.",
  "Use scalar, derived-table and nested subqueries, and subqueries inside INSERT, UPDATE and DELETE.",
  "Use window functions: aggregate windows, ROW_NUMBER, RANK, DENSE_RANK, running totals, LAG, LEAD and NTILE.",
 ],
 theory=
  "<p>A <b>subquery</b> is a query nested inside another statement. A non-correlated subquery runs once, before the outer query, and its result is used by the outer query. "
  "A single-row subquery returns one value; a multi-row subquery returns many values and needs a multi-row operator.</p>"
  + table(["Operator", "Meaning", "Window function", "Purpose"], [
   ["IN / NOT IN", "Equal to any / none of the values", "ROW_NUMBER()", "1, 2, 3, ... for each row"],
   ["&gt; ANY", "Greater than the minimum", "RANK() / DENSE_RANK()", "Rank with / without gaps after ties"],
   ["&gt; ALL", "Greater than the maximum", "SUM / AVG() OVER (...)", "Group value kept on every row"],
   ["= ANY", "Same as IN", "LAG() / LEAD() / NTILE(n)", "Previous / next row / n buckets"]], [17, 30, 26, 27]) +
  "<h4>Window syntax</h4>" + syntax("function() OVER ([PARTITION BY col] [ORDER BY col])"),
 result="Single-row, multi-row, scalar, derived-table, nested and DML subqueries, and the window functions were implemented successfully and verified, including the expected errors 1242 and 3593.",
),
9: dict(
 title="IMPLEMENTATION OF CORRELATED SUBQUERIES",
 aim="To write correlated subqueries in which the inner query refers to the outer query, and to use them with EXISTS, NOT EXISTS, UPDATE and DELETE.",
 objectives=[
  "Compare each row with its own group (department) instead of the whole table.",
  "Find the top N rows per group and the Nth highest value.",
  "Use correlated subqueries in the SELECT list, and EXISTS / NOT EXISTS (including the NOT IN NULL trap).",
  "Write correlated UPDATE and DELETE statements.",
 ],
 theory=
  "<p>A <b>correlated subquery</b> uses a column of the outer query, so it is evaluated once for every row of the outer query.</p>"
  + table(["Feature", "Non-correlated", "Correlated"], [
   ["Depends on the outer query", "No", "Yes (e2.dept_id = e1.dept_id)"],
   ["Times executed", "Once", "Once per outer row"],
   ["Typical use", "Compare with an overall value", "Compare with the row's own group"]], [34, 30, 36]) +
  "<p><b>EXISTS</b> is true when the subquery returns at least one row; <b>NOT EXISTS</b> is true when it returns none. "
  "Unlike NOT IN, NOT EXISTS is not affected by NULL values in the subquery.</p>"
  "<h4>Syntax</h4>" + syntax("SELECT e1.emp_name FROM Employees e1\nWHERE e1.salary > (SELECT AVG(e2.salary) FROM Employees e2 WHERE e2.dept_id = e1.dept_id);"),
 result="Correlated subqueries in WHERE and SELECT, EXISTS and NOT EXISTS, and correlated UPDATE and DELETE statements were implemented successfully and the outputs were verified.",
),
}
