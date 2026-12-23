# What Python scripts do most: objects, dictionaries, text, patterns, JSON, sorting. usage: work.py SIZE
import collections, hashlib, json, re, sys
n = int(sys.argv[1]); x = 42
def rnd(m):
    global x
    x = (x * 1103515245 + 12345) % 2147483648; return x // 65536 % m
class Item:
    def __init__(self, i): self.id, self.name, self.price = i, f"item {rnd(9999)}", rnd(100000) / 7
items = [Item(i) for i in range(n)]
by = collections.defaultdict(list)
for i in items: by[i.name[-2:]].append(i)
text = json.dumps([{"id": i.id, "name": i.name, "price": i.price} for i in items])
back = json.loads(text)
words = re.findall(r"item (\d+)", text)
back.sort(key=lambda d: (d["name"], d["price"]))
print(len(by), len(words), back[0]["name"], sum(map(len, ("%s:%.2f" % (d["name"], d["price"]) for d in back))), hashlib.sha256(text.encode()).hexdigest()[:8])
