from collections import Counter
import sys

counts = Counter(map(int, sys.stdin.read().split()))
product = 1
for id, _ in counts.most_common(3):
    product *= id
print(product)
