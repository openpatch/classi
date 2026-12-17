# Exam results for statistical analysis

Open **Results** or **Analysis** and select **Export results as CSV**. Files
use UTF-8, a comma separator, a decimal point and a header row. The suggested
filenames contain no exam or group names. Choose a distinct filename for
each exam to keep earlier exports.

## Raw scores

Choose **Raw scores** to hand the original marks to an analyst. Each row
represents one submitted paper. Each column after `paper` contains the points
entered for one scored expectation. No scores are ranked, rounded to whole
points or converted to percentages. Zero is a score. A blank cell means
there is no recorded mark, including for an unchosen elective or an item
on another variant.

For example, the first row below has a zero on the first item, 1.5 points
on the second and no mark on the third. The second row is a different variant.

```csv
paper,P1_I1,P1_I2,P1_I3,P2_I1
1,0,1.5,,
2,,,,7
```

`P1_I2` means paper 1, item 2. Paper 1 is the original exam. Variants follow
in display order. Each paper uses its own columns, even when two variants
have the same number of items. Selecting one variant before exporting limits
the file to that paper and retains its paper number.

Item numbers follow rubric order, skipping alternative notes and items with
no available points. For task numbers, item kinds and maximum points, use
**Individual responses** or the item rows in **Task and item summary**.
Match on `paper` and `item`. Each export shuffles responses independently,
so row positions cannot be used to link people between files. Keep the
rubric for each exam to check which items correspond across years.

## Other CSV files

- **Task and item summary** groups results by paper and level. Filter
  `level` to `task` or `item` before aggregating. `responses` counts students
  with at least one mark in the entry. `earned_pct` is 100 times
  `points_sum / scored_max_sum`. Only entered marks contribute to the
  denominator, matching the Analysis tab. `difficulty_pct` is 100 minus
  `earned_pct`, a descriptive percentage of points missed. Both percentages
  are empty when there are no marks.
- **Individual responses** contains one row per response and scored item.
  The shuffled response number links rows only within this file. Missing
  marks are blank. Exam totals use the grading rules for electives and are
  blank until scoring is complete. A total repeats across the same
  response's rows.

The combined results view keeps variants separate by paper number. Every
export uses only the roster assigned to each paper. Absent and excused
students and students with no entered scores are excluded. Exported data
omits names, database IDs, labels, descriptions, notes, grade overrides and
dates. Small groups and distinctive score patterns may still identify
individuals. Keep the files private.
