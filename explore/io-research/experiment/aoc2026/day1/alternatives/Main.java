import java.util.*;

public class Main {
    public static void main(String[] args) {
        Map<Long, Integer> counts = new HashMap<>();
        Scanner input = new Scanner(System.in);
        while (input.hasNextLong()) {
            long id = input.nextLong();
            counts.merge(id, 1, Integer::sum);
        }
        long product = counts.entrySet().stream()
                .sorted(Map.Entry.<Long, Integer>comparingByValue().reversed())
                .limit(3)
                .mapToLong(Map.Entry::getKey)
                .reduce(1, (a, b) -> a * b);
        System.out.println(product);
    }
}
