// Black-box tests of the SpendWise REST API (server must be running on :5000).
// Prints one line per test and saves the results to api_results.json.
// Every expense the tests create is deleted again.
const fs = require('fs');
const path = require('path');
const BASE = 'http://localhost:5000/api';

async function call(method, url, body) {
  const res = await fetch(BASE + url, {
    method, headers: { 'Content-Type': 'application/json' },
    body: body === undefined ? undefined : (typeof body === 'string' ? body : JSON.stringify(body)),
  });
  let json = null;
  try { json = await res.json(); } catch { /* empty body */ }
  return { status: res.status, json };
}

(async () => {
  const results = [];
  const t = (id, name, ok, detail) => {
    results.push({ id, name, ok, detail });
    console.log(`${id}  ${ok ? 'PASS' : 'FAIL'}  ${name.padEnd(44)} ${detail}`);
  };
  const valid = { title: 'API test lunch', amount: 180, category: 'Food', paymentMethod: 'UPI', date: '2026-11-17', tags: 'test, Office' };

  const before = (await call('GET', '/stats/summary')).json.data.count;

  let r = await call('POST', '/expenses', valid);
  const id = r.json?.data?._id;
  t('TC-01', 'Create a valid expense (POST)', r.status === 201 && !!id, `${r.status} Created, tags=${JSON.stringify(r.json?.data?.tags)}`);

  r = await call('POST', '/expenses', { title: 'X', amount: 0, category: 'Food', paymentMethod: 'UPI' });
  t('TC-02', 'Reject short title and zero amount', r.status === 400, `${r.status} ${r.json.details.join('; ')}`);

  r = await call('POST', '/expenses', { ...valid, category: 'Gold' });
  t('TC-03', 'Reject a category outside the enum', r.status === 400, `${r.status} ${r.json.details.join('; ')}`);

  r = await call('GET', `/expenses/${id}`);
  t('TC-04', 'Read one expense by _id (findOne)', r.status === 200 && r.json.data.title === valid.title, `${r.status} ${r.json.mongo[0].slice(0, 46)}...`);

  r = await call('GET', '/expenses/12345');
  t('TC-05', 'Malformed _id gives a clean error', r.status === 400, `${r.status} ${r.json.error}`);

  r = await call('GET', '/expenses/6afab68cfa7b34ce18acf000');
  t('TC-06', 'Unknown but valid _id', r.status === 404, `${r.status} ${r.json.error}`);

  r = await call('PUT', `/expenses/${id}`, { amount: 240 });
  t('TC-07', 'Update the amount (PUT, $set)', r.status === 200 && r.json.data.amount === 240, `${r.status} amount=${r.json.data.amount}`);

  r = await call('PUT', `/expenses/${id}`, { amount: -10 });
  t('TC-08', 'Update is validated (runValidators)', r.status === 400, `${r.status} ${r.json.details.join('; ')}`);

  r = await call('GET', '/expenses?search=LUNCH&limit=50');
  const allMatch = r.json.data.every((e) => /lunch/i.test(e.title + e.notes));
  t('TC-09', 'Case-insensitive search ($regex, $or)', r.status === 200 && allMatch, `${r.json.pagination.total} matches, all contain "lunch"`);

  r = await call('GET', '/expenses?category=Bills&from=2026-09-01&to=2026-11-30&limit=50');
  const inRange = r.json.data.every((e) => e.category === 'Bills' && e.date >= '2026-09-01');
  t('TC-10', 'Category + date range filter ($gte/$lte)', inRange, `${r.json.pagination.total} Bills rows from Sep to Nov`);

  r = await call('GET', '/expenses?page=2&limit=5&sort=-amount');
  const sorted = r.json.data.every((e, i, a) => i === 0 || a[i - 1].amount >= e.amount);
  t('TC-11', 'Pagination and sort (skip, limit)', r.json.data.length === 5 && sorted, `page 2 of ${r.json.pagination.pages}, 5 rows, amounts descending`);

  r = await call('GET', '/stats/summary');
  t('TC-12', 'Summary aggregation counts the new row', r.json.data.count === before + 1, `count ${before} -> ${r.json.data.count}, total=${r.json.data.total}`);

  r = await call('DELETE', `/expenses/${id}`);
  const after = (await call('GET', '/stats/summary')).json.data.count;
  t('TC-13', 'Delete the expense (deleteOne)', r.status === 200 && after === before, `${r.status} count back to ${after}`);

  r = await call('GET', '/nothing-here');
  t('TC-14', 'Unknown API route', r.status === 404, `${r.status} ${r.json.error}`);

  const passed = results.filter((x) => x.ok).length;
  console.log(`\n${passed} of ${results.length} tests passed`);
  fs.writeFileSync(path.join(__dirname, 'api_results.json'), JSON.stringify(results, null, 1));
})();
