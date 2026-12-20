const readline = require('readline');

class Prompt {
  constructor() {
    this.rl = readline.createInterface({
      input: process.stdin,
      output: process.stdout
    });
  }
  _readEnd(responses, doneFunction) {
    this.rl.close();
    doneFunction(responses);
  }
  _readPairs(pairs, responses, doneFunction) {
    if (pairs.length > 0) {
      var p0 = pairs[0][0];
      var p1 = pairs[0][1];
      this.rl.question(`(1) ${p0} or (2) ${p1}? `, (answer) => {
        responses.push([answer,p0,p1]);
        this._readPairs(pairs.slice(1),responses, doneFunction);
      });
    } else {
      this._readEnd(responses, doneFunction);
    }
  }
  forEach(pairsList, doneFunction) {
    this._readPairs(pairsList, [], doneFunction);
  }
}

module.exports.Prompt = Prompt;
