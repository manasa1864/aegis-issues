// Payment processing API — intentionally has issues for triage testing
const express = require('express');
const app = express();
app.use(express.json());

// ISSUE FODDER: No input validation
app.post('/pay', (req, res) => {
  const { amount, card } = req.body;
  // No validation — negative amounts accepted, card not validated
  console.log(`Processing $${amount} for card ${card}`);
  res.json({ success: true, charged: amount });
});

// ISSUE FODDER: Memory leak — array grows forever
const requests = [];
app.use((req, _res, next) => { requests.push({ url: req.url, time: Date.now() }); next(); });

// ISSUE FODDER: SQL injection vulnerability
app.get('/user/:id', (req, res) => {
  const query = `SELECT * FROM users WHERE id = ${req.params.id}`; // NOT parameterized
  res.json({ query }); // also leaks query structure
});

module.exports = app;
