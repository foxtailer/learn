# 001

```
 import csv

 with open(/home/nami/Desktop/Food_Inspections_20261204.csv', 'r') as f:
    food = list(csv.DictReader(f))

 print(*(f'{k}: {v}' for k, v in food[0].items()), sep='\n')

 {row['Results'] for row in food}

 fail = [row for row in food if row['Results'] == 'Fail']

 from collections import defaultdict
 fail_names = defaultdict(int)
    for row in fail:
       fail_names[row['AKA Name']] += 1

 from Collections import Counter  # Dict subclass
 fail_names2 = Counter(row['AKA Name'] for row in fail)
 fail_names2.most_common(5)
 
 fail = [{**row, 'DBA Name': row['DBA Name'].replace("'", '').upper()} for row in fail]

 by_year = defaultdict(Counter)
 for row in fail:
    # defdict[year_key] -> counter[strit_key] += 1
    by_year[row['Inspection Date'][-4:]] [row['Address']] +=1
 by_year['2015'].cost_common(5)

```
---


