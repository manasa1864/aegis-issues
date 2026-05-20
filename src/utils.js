// Utility functions
function formatCurrency(amount, currency = 'USD') {
  return new Intl.NumberFormat('en-US', { style: 'currency', currency }).format(amount);
}

function retry(fn, times = 3) {
  // BUG: doesn't actually retry, just calls once
  return fn();
}

// Performance issue: O(n²) sort
function findDuplicates(arr) {
  const dups = [];
  for (let i = 0; i < arr.length; i++)
    for (let j = i + 1; j < arr.length; j++)
      if (arr[i] === arr[j] && !dups.includes(arr[i])) dups.push(arr[i]);
  return dups;
}

module.exports = { formatCurrency, retry, findDuplicates };
