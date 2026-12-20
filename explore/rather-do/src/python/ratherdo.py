# ratherdo.py
import sys
import json

def make_answer_cache(techs):
    """
    Asks only the questions necessary to create a ranking between each unique
    pair of technologies. This cache can later be used by the sorting
    algorithms to know when a swap should take place. Basically we're creating
    an ordering between all of the possible pairs. Consider where integers have
    a natural ordering between them and this method does the same within the
    given set.
    """
    cache = []
    ks = list(techs.keys())
    for i, t0 in enumerate(ks[0:-1]):
        for t1 in ks[i:]:
            if t0 != t1:
                cmp = input('{} (1) or {} (2) ? '.format(t0,t1))
                if cmp == '1':
                    cache.append((t0,t1))
                else:
                    cache.append((t1,t0))
    return set(cache)

def rank_by_select_sort_with_cache(techs, cache):
    techs = list(techs.keys())
    n = len(techs)
    for j in range(0, n-1):
        themin = j # Best starts as the first element
        # Find the minimum in the REST of the list
        for i in range(j+1, n):
            #if techs[i] < techs[themin]:
            #    themin = i
            if (techs[i],techs[themin]) in cache:
                # Then the user has rated techs[i] OVER techs[themin]
                themin = i
        # If the new minimum ISNT the same as the one we started with swap them
        if themin != j:
            tmp = techs[j]
            techs[j] = techs[themin]
            techs[themin] = tmp
    return techs

def rank_by_select_sort(techs):
    """
    A proper ranking using a sorting algorithm and the user as the comparison
    check. The drawback of this method is that the user responses to the
    questions are now tied to the algorithms progression and the user may have
    to answer the same question twice. It is possible to cache the answers but
    if I go down that road then I think there's a better way.
    """
    techs = list(techs.keys())
    n = len(techs)
    for j in range(0, n-1):
        themin = j # Best starts as the first element
        # Find the minimum in the REST of the list
        for i in range(j+1, n):
            #if techs[i] < techs[themin]:
            #    themin = i
            cmp = input('{} (1) or {} (2) ? '.format(techs[i],techs[themin]))
            if cmp == '1':
                themin = i
        # If the new minimum ISNT the same as the one we started with swap them
        if themin != j:
            tmp = techs[j]
            techs[j] = techs[themin]
            techs[themin] = tmp
    print(techs)

def rank_by_votes_with_cache(techs, cache):
    """
    WARNING: This function MODIFIES techs
    Rank by votes using the given answer cache
    """
    ks = list(techs.keys())
    # Don't need the last one because we'll have compared them all by the end
    for i, t0 in enumerate(ks[0:-1]):
        # Shrink the list as we progress because all the previous ones will
        # have already been compared
        for t1 in ks[i:]:
            if t0 != t1:
                if (t0,t1) in cache:
                    techs[t0] += 1
                else:
                    techs[t1] += 1
    return sorted(techs.items(), key=lambda x: x[1], reverse=True)

def rank_by_votes(techs):
    """
    WARNING: This function MODIFIES techs
    So right now this is a weird way to compare because we're actually not
    comparing the two technologies to eachother in place yet, just voting for
    a particular technology X times during the whole process of comparison.
    Technology X won N votes during the process.
    """
    ks = list(techs.keys())
    # Don't need the last one because we'll have compared them all by the end
    for i, t0 in enumerate(ks[0:-1]):
        # Shrink the list as we progress because all the previous ones will
        # have already been compared
        for t1 in ks[i:]:
            if t0 != t1:
                cmp = input('{} (1) or {} (2) ? '.format(t0,t1))
                if cmp == '1':
                    techs[t0] += 1
                else:
                    techs[t1] += 1
    return techs

def rather_do():
    done = False
    techs = {}
    while not done:
        i = input('Enter a technology, "rank", or "quit": ')
        if i == "quit":
            done = True
        elif i == "rank":
            rank_them(techs)
        else:
            techs[i] = 0

def rather_do_from_file(techs):
    t = dict(zip(techs,[0]*len(techs)))
    cache = make_answer_cache(t)
    print("Cache:",cache)
    print("By votes:",rank_by_votes_with_cache(t,cache))
    print("By select sort:",rank_by_select_sort_with_cache(t,cache))

def main():
    if len(sys.argv) == 2:
        with open(sys.argv[1],'r') as f:
            rather_do_from_file(json.load(f))
    else:
        rather_do()

if __name__ == '__main__':
    main()
