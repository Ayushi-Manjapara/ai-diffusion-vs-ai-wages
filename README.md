# AI Adoption and AI Job Pay in R

This project explores the relationship between AI adoption across different economies and salaries in AI-related jobs.

Using R, I analysed AI adoption data and job-market records to compare salary trends across economies and take a closer look at Singapore's AI job market.

This project was completed as part of the SUSS ANL501 Data Visualisation and Storytelling course.

## How to run the analysis

1. Install current versions of the R packages once. The script uses the join relationship checks introduced in dplyr 1.1.1.

```r
install.packages(c("tidyverse", "ggrepel"))
```
2. Prepare the data 
Create a folder called data/ in the project directory and place the following CSV files inside:

- AI_Diffusion_Q12026_Update.csv – AI adoption data across 147 economies.
- ai_jobs_market_2025_2026.csv – 1,500 AI job-market records.

3. Run the analysis

Open the project folder in the terminal and run:

```bash
Rscript analysis.R
```

The script creates `outputs/` automatically.

## What the code does

1. Reads the CSVs, normalizes economy names, and parses diffusion percentages on a 0–100 scale.
2. Checks input parsing, unique IDs and economy keys, and diffusion bounds. Flags salary-range and experience-band discrepancies.
3. Excludes 82 records labeled `Global` from the economy join. Checks that each named economy matches one diffusion record and that the join preserves the expected row count. The supplied files yield 1,418 matched records across 13 economies.
4. Aggregates salaries and recorded premiums by economy, and summarizes the 71 Singapore records by company and role group.
5. Exports the audit, summary tables, and six PNG charts with ggplot2.


## Note
- All salary figures are in nominal USD.
- The analysis is exploratory and shows comparisons rather than proving a direct relationship between AI adoption and salary.

## Key Findings
- **Adoption and the AI wage premium are weakly negatively related** across 13 economies
- **In Singapore, firm size matters more as experience grows.** Entry-level pay is similar across
  firm types, but at Lead level Big Tech averages ~$283k vs ~$213k at Startups/SMEs.
- **LLM roles pay more but earn a lower premium** (~9.0% vs ~11.4% for other AI roles), with
  faster demand growth (~44% vs ~28% YoY).



