# AI Adoption and AI Job Pay in R

This project explores the relationship between AI adoption across different economies and salaries in AI-related jobs.

Using R, I analysed AI adoption data and job-market records to compare salary trends across economies and take a closer look at Singapore's AI job market.

- AI_Diffusion_Q12026_Update.csv – AI adoption data across 147 economies.
- ai_jobs_market_2025_2026.csv – 1,500 AI job-market records.

This project was completed as part of the SUSS ANL501 Data Visualisation and Storytelling course.

## What the code does

1. Reads the CSVs, normalizes economy names, and parses diffusion percentages on a 0–100 scale.
2. Checks for missing values and duplicate IDs or economies.
3. Joins the datasets by economy, excluding records labelled Global from the economy comparisons.
4. Compares salaries and premiums across 13 economies, and looks at Singapore by experience, company size and role type.
5. Exports six ggplot2 charts to outputs/.

## Note
- All salary figures are in nominal USD.
- The analysis is exploratory and shows comparisons rather than proving a direct relationship between AI adoption and salary.

## Key Findings
- **Adoption and the AI wage premium are weakly negatively related** across 13 economies
- **In Singapore, firm size matters more as experience grows.** Entry-level pay is similar across
  firm types, but at Lead level Big Tech averages ~$283k vs ~$213k at Startups/SMEs.
- **LLM roles pay more but earn a lower premium** (~9.0% vs ~11.4% for other AI roles), with
  faster demand growth (~44% vs ~28% YoY).



