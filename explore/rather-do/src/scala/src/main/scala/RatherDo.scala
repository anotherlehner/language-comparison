package ml {
  object RatherDo {
    def getTechnologies() : List[String] = {
      return List("a","b","c");
    }

    def prompt(msg: String, random:Boolean = false): Int = {
      if (random) randomResponse()
      else {
        print(msg);
        var i = -1;
        while (i != 1 && i != 2) {
          i = Console.readInt();
        }
        return i;
      }
    }

    def randomResponse(): Int = scala.util.Random.nextInt(2)+1

    def makePairsList(technologies: List[String]): List[(String,String)] = {
      var ts: List[(String,String)] = List();
      // TODO: is there a more efficient way of doing this?
      for (t1 <- technologies) {
        for (t2 <- technologies) {
          if (!ts.contains((t1,t2)) && !ts.contains((t2,t1)) && t1 != t2)
            ts = (t1,t2) :: ts;
        }
      }
      return ts;
    }

    def askAbout(technologies: List[(String,String)]):
        List[(String,Int)] = {
      var votes: List[(String, Int)] = List();
      val pmsg = (a: String, b: String) => "(1) "+ a + " or (2) " + b + " ? ";
      technologies.map {case (a,b) => {
        val pr = prompt(pmsg(a,b),true);
        // This seems really silly, has to be a better way...
        if (pr == 1) {
          votes = (a,1) :: votes;
          votes = (b,0) :: votes;
        } else {
          votes = (b,1) :: votes;
          votes = (a,0) :: votes;
        }
      }};
      return votes;
    }

    def tallyVotes(votes: List[(String,Int)]): Map[String,Int] = {
      // Group the votes by the first tuple element (name of technology)
      // and then map across those while also mapping over the chain and summing
      // the votes.
      votes.groupBy(_._1).map { case (v,chain) => (v,chain.map(_._2).sum)}
    }

    def runRatherDo() = {
      tallyVotes(askAbout(makePairsList(getTechnologies())));
    }

    def main(args: Array[String]) = {
      println(runRatherDo());
    }
  }
}
