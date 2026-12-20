import java.util.Scanner;
import java.util.Arrays;
import java.util.List;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Map;
import java.util.Collections;

class Response {
  public int index;
  public String t1;
  public String t2;
  public Response(int index, String t1, String t2) {
    this.index=index;
    this.t1=t1;
    this.t2=t2;
  }
}

public class RatherDo {
  private List<String> techs;
  private Scanner scan;
  private List<Response> responses;
  private Map<String,Integer> votes;

  public RatherDo(String[] techs) {
    scan = new Scanner(System.in);
    this.techs=Arrays.asList(techs);
    votes = new HashMap<>();
    initTally();
    printTechs();
    getResponses();
    tallyVotes();
    printVotes();
  }

  void initTally() {
    techs.forEach((t) -> votes.put(t,0));
  }

  Response getResponse(String t1, String t2) {
    System.out.println("(1) "+t1+" or (2) "+t2+" ? ");
    return new Response(scan.nextInt(),t1,t2);
  }

  void getResponses() {
    List<Response> responses = new ArrayList<>();
    for (String t1 : techs.subList(0,techs.size()-1)) {
      for (String t2 : techs.subList(1,techs.size())) {
        if (!t1.equals(t2)) {
          responses.add(getResponse(t1,t2));
        }
      }
    }
    this.responses = responses;
  }

  void tally(String t, Map<String,Integer> votes) {
    if (votes.containsKey(t))
      votes.put(t, votes.get(t) + 1);
    else
      votes.put(t, 1);
  }

  void tallyVotes() {
    for (Response r : responses) {
      if (r.index == 1) {
        tally(r.t1,votes);
      } else {
        tally(r.t2,votes);
      }
    }
  }

  void printVotes() {
    votes.entrySet().stream()
      .sorted((a,b) -> b.getValue().compareTo(a.getValue()))
      .forEach(v -> System.out.println(v.getKey() + ": " + v.getValue()));
  }

  void printTechs() {
    techs.forEach((v) -> System.out.println(v));
    System.out.println();
  }

  public static void main(String[] args) {
    String[] techs = {"java","c++","javascript"};
    RatherDo r = new RatherDo(techs);
  }
}
