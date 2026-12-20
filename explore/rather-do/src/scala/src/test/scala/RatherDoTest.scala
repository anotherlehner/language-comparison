import org.scalatest.FunSuite
import ml.RatherDo

class RatherDoSuite extends FunSuite {
  var rdo = RatherDo
  val ts = List("a","b","c");
  val expectedPairs = List(("a","b"),("b","c"),("a","c"));

  test("try it out") {
    assert(rdo != null);
  }

  test("try random prompt") {
    val rp = rdo.prompt("",true);
    assert(rp == 1 || rp == 2);
  }

  test("make pairs list") {
    val pairs = rdo.makePairsList(ts);
    assert(pairs.length == expectedPairs.length);
    pairs.foreach(
      p => assert(expectedPairs.contains(p)));
  }

  test("ask about the pairs") {
    val asked = rdo.askAbout(expectedPairs);
    assert(asked.length == ts.length * 2);
    var nVotes = 0;
    asked.foreach(
      a => {
        assert(ts.contains(a._1));
        nVotes += a._2;
      }
    );
    assert(nVotes == ts.length);
  }

  test("tally votes") {
    val votes = List(("a", 1), ("a", 0), ("b",1), ("b",0));
    val expectedTally = Map(("a", 1), ("b", 1));
    val tally = rdo.tallyVotes(votes);
    assert(tally.size == expectedTally.size);
    // make sure all the expected results exist in the result
    tally.foreach((k) => assert(expectedTally.exists(_ == (k._1,k._2))));
  }
}
