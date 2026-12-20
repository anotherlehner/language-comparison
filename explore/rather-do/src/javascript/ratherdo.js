// ratherdo.js
const prompt = require('./prompt.js');
const fs = require('fs');

function pairsList(items) {
  var pairs = [];
  items.slice(0,items.length-1).forEach((e1) => {
    items.slice(1).forEach((e2) => {
      if (e1 !== e2) {
        pairs.push([e1,e2]);
      }
    });
  });
  return pairs;
}

function getSortedKeys(obj) {
    var items = [];
    for(var key in obj) items.push([key,obj[key]]);
    return items.sort((a,b) => b[1] - a[1]);
}

function tallyVotes(responses) {
  let votes = {};
  responses.forEach((r) => {
    let [v,a,b] = r;
    if (Number(v) === 1) {
      votes[a] = (votes[a] || 0) + 1;
    } else {
      votes[b] = (votes[b] || 0) + 1;
    }
  });
  return getSortedKeys(votes);
}

function getRandomResponse() {
  return Math.floor(Math.random() * 2 + 1); // should return 1 or 2
}

function randomResponses(pairs, next) {
  var responses = [];
  pairs.forEach(([a,b]) => responses.push([getRandomResponse(),a,b]));
  next(responses);
}

fs.readFile('techs.json', {encoding: 'utf8'}, (err, data) => {
  if (err) throw err;
  //var responses = new prompt.Prompt().forEach(pairsList(JSON.parse(data)),
  //  (rs) => console.log(tallyVotes(rs)));
  var responses = randomResponses(pairsList(JSON.parse(data)),
    (rs) => console.log(tallyVotes(rs)));
});
