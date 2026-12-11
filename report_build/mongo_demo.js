// Runs the MongoDB commands shown in the mini-project chapter against the live
// expense_tracker database and saves the command text + real output (mongosh style)
// to mongo_results.json. Demo documents it inserts are deleted again at the end.
const path = require('path');
const fs = require('fs');
const util = require('util');
const APP = 'C:/Users/Soham Randive/Desktop/MongoDB APP';
const { MongoClient, ObjectId } = require(path.join(APP, 'node_modules/mongodb'));

// Make dates and ObjectIds print the way mongosh prints them
function shellify(v) {
  if (v instanceof Date) return { [util.inspect.custom]: () => `ISODate('${v.toISOString()}')` };
  if (v instanceof ObjectId) return { [util.inspect.custom]: () => `ObjectId('${v.toHexString()}')` };
  if (Array.isArray(v)) return v.map(shellify);
  if (v && typeof v === 'object') {
    const o = {};
    for (const [k, x] of Object.entries(v)) o[k] = shellify(x);
    return o;
  }
  return v;
}
const show = (v) => (typeof v === 'string' ? v : util.inspect(shellify(v), { depth: 8, breakLength: 96, compact: 3 }));

(async () => {
  const client = await MongoClient.connect('mongodb://127.0.0.1:27017');
  const db = client.db('expense_tracker');
  const ex = db.collection('expenses');
  const out = {};
  const rec = async (key, cmd, fn) => {
    const parts = [];
    for (const [c, f] of Array.isArray(cmd) ? cmd : [[cmd, fn]]) {
      const r = await f();
      parts.push({ cmd: c, out: show(r) });
    }
    out[key] = parts;
  };

  const info = await db.admin().serverInfo();
  await rec('collections', [
    ['db.version()', async () => info.version],
    ['db.getCollectionNames()', async () => (await db.listCollections().toArray()).map((c) => c.name)],
    ['db.expenses.countDocuments()', async () => ex.countDocuments()],
  ]);

  await rec('findOne', 'db.expenses.findOne({ title: "Groceries from DMart" })',
    async () => ex.findOne({ title: 'Groceries from DMart' }));

  // ---------- CRUD on demo documents ----------
  let demoId;
  await rec('insertOne', [
    [`db.expenses.insertOne({
  title: "MongoDB lab manual", amount: 450, category: "Education",
  paymentMethod: "UPI", date: ISODate("2026-11-17"),
  notes: "Report demo", tags: ["college"],
  createdAt: new Date(), updatedAt: new Date() })`, async () => {
      const now = new Date();
      const r = await ex.insertOne({ title: 'MongoDB lab manual', amount: 450, category: 'Education', paymentMethod: 'UPI',
        date: new Date('2026-11-17T00:00:00Z'), notes: 'Report demo', tags: ['college'], createdAt: now, updatedAt: now });
      demoId = r.insertedId;
      return { acknowledged: r.acknowledged, insertedId: r.insertedId };
    }],
  ]);
  out.insertOne.push({ cmd: 'db.expenses.insertMany([ {...}, {...} ])  // two more demo expenses, tag "demo"', out: show(await (async () => {
    const now = new Date();
    const r = await ex.insertMany([
      { title: 'Printout charges', amount: 60, category: 'Education', paymentMethod: 'Cash', date: new Date('2026-11-16T00:00:00Z'), notes: '', tags: ['demo'], createdAt: now, updatedAt: now },
      { title: 'Auto to campus', amount: 90, category: 'Transport', paymentMethod: 'UPI', date: new Date('2026-11-16T00:00:00Z'), notes: '', tags: ['demo'], createdAt: now, updatedAt: now },
    ]);
    return { acknowledged: r.acknowledged, insertedIds: r.insertedIds };
  })()) });

  await rec('readFilter', `db.expenses.find(
  { category: "Food" },
  { _id: 0, title: 1, amount: 1, paymentMethod: 1 }
).sort({ amount: -1 }).limit(3)`, async () =>
    ex.find({ category: 'Food' }, { projection: { _id: 0, title: 1, amount: 1, paymentMethod: 1 } }).sort({ amount: -1 }).limit(3).toArray());

  await rec('operators', [
    [`db.expenses.find(
  { amount: { $gte: 1000 }, paymentMethod: { $in: ["Card", "Net Banking"] } },
  { _id: 0, title: 1, amount: 1, paymentMethod: 1 }).sort({ amount: -1 })`, async () =>
      ex.find({ amount: { $gte: 1000 }, paymentMethod: { $in: ['Card', 'Net Banking'] } },
        { projection: { _id: 0, title: 1, amount: 1, paymentMethod: 1 } }).sort({ amount: -1 }).toArray()],
    [`db.expenses.find(
  { $or: [{ title: /coffee|dinner/i }, { notes: /coffee|dinner/i }],
    date: { $gte: ISODate("2026-10-01"), $lte: ISODate("2026-11-30") } },
  { _id: 0, title: 1, date: 1 })`, async () =>
      ex.find({ $or: [{ title: /coffee|dinner/i }, { notes: /coffee|dinner/i }],
        date: { $gte: new Date('2026-10-01T00:00:00Z'), $lte: new Date('2026-11-30T00:00:00Z') } },
      { projection: { _id: 0, title: 1, date: 1 } }).toArray()],
    ['db.expenses.countDocuments({ tags: "weekend" })', async () => ex.countDocuments({ tags: 'weekend' })],
    ['db.expenses.distinct("paymentMethod")', async () => ex.distinct('paymentMethod')],
  ]);

  await rec('update', [
    [`db.expenses.updateOne(
  { _id: ObjectId("${demoId}") },
  { $set: { amount: 520 }, $push: { tags: "books" },
    $currentDate: { updatedAt: true } })`, async () => {
      const r = await ex.updateOne({ _id: demoId }, { $set: { amount: 520 }, $push: { tags: 'books' }, $currentDate: { updatedAt: true } });
      return { acknowledged: r.acknowledged, matchedCount: r.matchedCount, modifiedCount: r.modifiedCount };
    }],
    [`db.expenses.findOne({ _id: ObjectId("${demoId}") },
  { _id: 0, title: 1, amount: 1, tags: 1 })`, async () =>
      ex.findOne({ _id: demoId }, { projection: { _id: 0, title: 1, amount: 1, tags: 1 } })],
    [`db.expenses.updateMany({ tags: "demo" },
  { $set: { notes: "edited by updateMany" } })`, async () => {
      const r = await ex.updateMany({ tags: 'demo' }, { $set: { notes: 'edited by updateMany' } });
      return { acknowledged: r.acknowledged, matchedCount: r.matchedCount, modifiedCount: r.modifiedCount };
    }],
  ]);

  await rec('delete', [
    [`db.expenses.deleteOne({ _id: ObjectId("${demoId}") })`, async () => {
      const r = await ex.deleteOne({ _id: demoId });
      return { acknowledged: r.acknowledged, deletedCount: r.deletedCount };
    }],
    ['db.expenses.deleteMany({ tags: "demo" })', async () => {
      const r = await ex.deleteMany({ tags: 'demo' });
      return { acknowledged: r.acknowledged, deletedCount: r.deletedCount };
    }],
    ['db.expenses.countDocuments()', async () => ex.countDocuments()],
  ]);

  // ---------- Indexes ----------
  await rec('indexes', 'db.expenses.getIndexes()', async () => ex.indexes());
  await rec('explain', `const e = db.expenses.find({ category: "Food" })
                        .sort({ date: -1 }).explain("executionStats");
({ stage: e.queryPlanner.winningPlan.inputStage.stage,
   index: e.queryPlanner.winningPlan.inputStage.indexName,
   keysExamined: e.executionStats.totalKeysExamined,
   docsExamined: e.executionStats.totalDocsExamined,
   returned: e.executionStats.nReturned })`, async () => {
    const e = await ex.find({ category: 'Food' }).sort({ date: -1 }).explain('executionStats');
    let st = e.queryPlanner.winningPlan;
    while (st && st.stage !== 'IXSCAN' && st.stage !== 'COLLSCAN') st = st.inputStage || (st.queryPlan && st.queryPlan.inputStage) || st.queryPlan;
    return { stage: st.stage, index: st.indexName, keysExamined: e.executionStats.totalKeysExamined,
      docsExamined: e.executionStats.totalDocsExamined, returned: e.executionStats.nReturned };
  });

  // ---------- Aggregation ----------
  await rec('aggCategory', `db.expenses.aggregate([
  { $group: { _id: "$category", total: { $sum: "$amount" }, count: { $sum: 1 } } },
  { $sort: { total: -1 } },
  { $project: { _id: 0, category: "$_id", total: 1, count: 1 } }
])`, async () => ex.aggregate([
    { $group: { _id: '$category', total: { $sum: '$amount' }, count: { $sum: 1 } } },
    { $sort: { total: -1 } }, { $project: { _id: 0, category: '$_id', total: 1, count: 1 } }]).toArray());

  await rec('aggSummary', `db.expenses.aggregate([
  { $match: { date: { $gte: ISODate("2026-09-01") } } },
  { $group: { _id: null, total: { $sum: "$amount" }, count: { $sum: 1 },
              average: { $avg: "$amount" }, largest: { $max: "$amount" } } },
  { $project: { _id: 0, total: 1, count: 1, largest: 1,
                average: { $round: ["$average", 2] } } }
])`, async () => ex.aggregate([
    { $match: { date: { $gte: new Date('2026-09-01T00:00:00Z') } } },
    { $group: { _id: null, total: { $sum: '$amount' }, count: { $sum: 1 }, average: { $avg: '$amount' }, largest: { $max: '$amount' } } },
    { $project: { _id: 0, total: 1, count: 1, largest: 1, average: { $round: ['$average', 2] } } }]).toArray());

  await rec('aggMonthly', `db.expenses.aggregate([
  { $group: { _id: { $dateToString: { format: "%Y-%m", date: "$date" } },
              total: { $sum: "$amount" }, count: { $sum: 1 } } },
  { $sort: { _id: 1 } },
  { $project: { _id: 0, month: "$_id", total: 1, count: 1 } }
])`, async () => ex.aggregate([
    { $group: { _id: { $dateToString: { format: '%Y-%m', date: '$date' } }, total: { $sum: '$amount' }, count: { $sum: 1 } } },
    { $sort: { _id: 1 } }, { $project: { _id: 0, month: '$_id', total: 1, count: 1 } }]).toArray());

  await rec('aggUnwind', `db.expenses.aggregate([
  { $unwind: "$tags" },
  { $group: { _id: "$tags", uses: { $sum: 1 }, spent: { $sum: "$amount" } } },
  { $sort: { uses: -1 } }
])`, async () => ex.aggregate([{ $unwind: '$tags' },
    { $group: { _id: '$tags', uses: { $sum: 1 }, spent: { $sum: '$amount' } } }, { $sort: { uses: -1, _id: 1 } }]).toArray());

  await rec('aggBucket', `db.expenses.aggregate([
  { $bucket: { groupBy: "$amount", boundaries: [0, 250, 500, 1000, 2000, 5000],
               default: "other",
               output: { expenses: { $sum: 1 }, total: { $sum: "$amount" } } } }
])`, async () => ex.aggregate([{ $bucket: { groupBy: '$amount', boundaries: [0, 250, 500, 1000, 2000, 5000], default: 'other',
    output: { expenses: { $sum: 1 }, total: { $sum: "$amount" } } } }]).toArray());

  await rec('aggFacet', `db.expenses.aggregate([
  { $facet: {
      byPayment: [ { $group: { _id: "$paymentMethod", total: { $sum: "$amount" } } },
                   { $sort: { total: -1 } } ],
      bigSpends: [ { $match: { amount: { $gte: 1500 } } }, { $count: "count" } ]
  } }
])`, async () => ex.aggregate([{ $facet: {
    byPayment: [{ $group: { _id: '$paymentMethod', total: { $sum: '$amount' } } }, { $sort: { total: -1 } }],
    bigSpends: [{ $match: { amount: { $gte: 1500 } } }, { $count: 'count' }] } }]).toArray());

  fs.writeFileSync(path.join(__dirname, 'mongo_results.json'), JSON.stringify(out, null, 1));
  await client.close();
  console.log('saved', Object.keys(out).length, 'groups; final count', await (async () => out.delete[2].out)());
})().catch((e) => { console.error(e); process.exit(1); });
