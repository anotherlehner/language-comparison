/*
This is a basic function that returns an object that will provide a forEach
function for processing a list of pairs and prompting for a response to each
one and then returning a list of those combined responses into triplets.

This code isn't very useful really because it doesn't accept a callback in
foreach, which would need to be added so that a caller could get answers once
this thing is done. Remember, in javascript is no waiting, everything is
asynchronous, so there needs to be a mechanism to call the caller back when
the processing is finished.
*/
//var responses = r.prompt().forEach(pairsList(['a','b','c']));
const prompt = function() {
  const readline = require('readline');
  const rl = readline.createInterface({
    input: process.stdin,
    output: process.stdout
  });

  const readEnd = function(responses) {
    //console.log(responses);
    rl.close();
    return responses;
  };

  const readPairs = function(pairs, responses) {
    if (pairs.length > 0) {
      var p0 = pairs[0][0];
      var p1 = pairs[0][1];
      rl.question(`(1) ${p0} or (2) ${p1}? `, (answer) => {
        responses.push([answer,p0,p1]);
        readPairs(pairs.slice(1),responses);
      });
    } else {
      readEnd(responses);
    }
  };

  return {
    forEach: (pairsList) => readPairs(pairsList, [])
  };
}

module.exports.prompt = prompt;
