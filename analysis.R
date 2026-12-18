# Load required libraries
library(tidyverse)
library(ggrepel)
library(scales)

# Create outputs folder if it does not exist
if (!dir.exists("outputs")) {
  dir.create("outputs")
}

# Read data from data folder
ai_diffusion <- read_csv("data/AI_Diffusion_Q12026_Update.csv")
ai_jobs <- read_csv("data/ai_jobs_market_2025_2026.csv")

# Check the structure of the data frames

str(ai_diffusion)
head(ai_diffusion)

str(ai_jobs)
head(ai_jobs)

################################################
# Data Pre-processing
################################################

# Clean variable names to remove " "
colnames(ai_diffusion) <- gsub(pattern = " ", replacement = "_" , x = colnames(ai_diffusion))
colnames(ai_diffusion)

# Clean to remove "%" to convert to numeric 
ai_diffusion$H1_2025_AI_Diffusion <- gsub(pattern = "%", replacement = "" , x = ai_diffusion$H1_2025_AI_Diffusion)
ai_diffusion$H2_2025_AI_Diffusion <- gsub(pattern = "%", replacement = "" , x = ai_diffusion$H2_2025_AI_Diffusion)
ai_diffusion$Q1_2026_AI_Diffusion <- gsub(pattern = "%", replacement = "" , x = ai_diffusion$Q1_2026_AI_Diffusion)

# Convert to numeric
ai_diffusion$H1_2025_AI_Diffusion <- as.numeric(ai_diffusion$H1_2025_AI_Diffusion)
ai_diffusion$H2_2025_AI_Diffusion <- as.numeric(ai_diffusion$H2_2025_AI_Diffusion)
ai_diffusion$Q1_2026_AI_Diffusion <- as.numeric(ai_diffusion$Q1_2026_AI_Diffusion)


# Missing values
colSums(is.na(ai_diffusion))
colSums(is.na(ai_jobs))

# Check for duplicates 
sum(duplicated(ai_jobs$job_id))
sum(duplicated(ai_diffusion$Economy))

# Correct invalid UTF-8 character in Economy
ai_diffusion$Economy[68]
ai_diffusion$Economy[68] <- "Türkiye"

ai_diffusion$Economy[ai_diffusion$Economy == "United States"] <- "USA"
ai_diffusion$Economy[ai_diffusion$Economy == "United Kingdom"] <- "UK"
ai_diffusion$Economy[ai_diffusion$Economy == "United Arab Emirates"] <- "UAE"


# Reshape diffusion data from wide format to long format
# Create one row per economy and time period
ai_diffusion_long <- ai_diffusion %>%
  pivot_longer(
    cols = c(H1_2025_AI_Diffusion, H2_2025_AI_Diffusion, Q1_2026_AI_Diffusion),
    names_to = "Time_Period", #Change the column names to a new column called "Time Period"
    values_to = "Diffusion" #Put the values to a new column called "Diffusion"
  )

ai_diffusion_long$Period <- factor(
  ai_diffusion_long$Time_Period,
  levels = c("H1_2025_AI_Diffusion", "H2_2025_AI_Diffusion", "Q1_2026_AI_Diffusion"),
  labels = c("H1 2025", "H2 2025", "Q1 2026")
)

# View data
View(ai_diffusion)
View(ai_jobs)

################################################
# Data Analysis and Visualisation
################################################

################################################################################################
# Visualisation 1: Top 6 Economies by AI Diffusion in Q1 2026 
################################################################################################

# Get names of top 6 economies by Q1 2026 diffusion
ai_diffusion_sorted <- ai_diffusion %>% arrange(desc(Q1_2026_AI_Diffusion))
top6_names <- head(ai_diffusion_sorted$Economy, 6)

# Filter the long format data to the 6 economies
top6_diffusion_long <- ai_diffusion_long %>%
  filter(Economy %in% top6_names)

# Plot the line graph 
ggplot(data = top6_diffusion_long, 
       mapping = aes(x = Period, y = Diffusion, group = Economy, color = Economy)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  labs(
    title = "AI Diffusion Has Risen Steadily Across Leading Economies",
    subtitle = "Top 6 economies by Q1 2026 diffusion rate",
    caption = "Source: AI Diffusion Index (Q1 2026)",
    x = "Time Period",
    y = "AI Diffusion (%)",
    color = "Economy"
  ) +
  theme_minimal()

# Save the plot as a PNG file
ggsave("outputs/plot1.png", width = 10, height = 6, dpi = 300)

################################################################################################
# Visualisation 2: AI premium vs AI diffusion
################################################################################################

# Join AI job-market data with Q1 2026 AI diffusion data by country
ai_combined <- left_join(
  x = ai_jobs,
  y = ai_diffusion %>% 
    select(Economy, Q1_2026_AI_Diffusion),
  by = c("country" = "Economy")
)

table(ai_combined$country[is.na(ai_combined$Q1_2026_AI_Diffusion)])

# Exclude "Global" from the analysis
ai_combined_country <- ai_combined %>%
  filter(country != "Global")

sum(is.na(ai_combined_country$Q1_2026_AI_Diffusion))

# Calculate average AI salary premium by country
premium_by_country <- ai_combined_country %>%
  group_by(country, Q1_2026_AI_Diffusion) %>%
  summarise(
    mean_premium = mean(ai_salary_premium_pct),
  ) %>%
  arrange(desc(mean_premium))

premium_by_country

# Create scatter plot of AI diffusion vs average salary premium
ggplot(data = premium_by_country, 
       mapping = aes(x = Q1_2026_AI_Diffusion, y = mean_premium)) +
  geom_point(color = "salmon", size = 2) +
  geom_point(data = subset(premium_by_country, country == "Singapore"), # Highlight Singapore
             color = "#00BFC4", size = 3) +
  geom_smooth(method = "lm", se = FALSE, colour = "darkgray") +
  geom_text_repel(aes(label = country)) + # Add country labels to points
  labs(
    title = "AI Diffusion Does Not Guarantee Higher Salary Premiums",
    subtitle = "13 economies with matching diffusion and job-market data",
    caption = "Source: AI Diffusion Index (Q1 2026); AI Jobs Market Dataset (2025–2026)",
    x = "Q1 2026 AI Diffusion (%)",
    y = "Average AI Salary Premium (%)"
  ) +
  theme_minimal()

# Save the plot as a PNG file
ggsave("outputs/plot2.png", width = 10, height = 6, dpi = 300)

################################################################################################
# Visualisation 3: AI Diffusion vs Average AI salary
################################################################################################

# Calculate average salary by country
salary_by_country <- ai_combined_country %>%
  group_by(country, Q1_2026_AI_Diffusion) %>%
  summarise(
    mean_salary = mean(annual_salary_usd),
  ) %>%
  arrange(desc(mean_salary))

salary_by_country

# Create scatter plot of AI diffusion vs average salary
ggplot(data = salary_by_country, 
       mapping = aes(x = Q1_2026_AI_Diffusion, y = mean_salary)) +
  geom_point(color = "salmon", size = 2) +
  geom_point(
    data = subset(salary_by_country, country == "Singapore"), # Highlight Singapore
    color = "#00BFC4", size = 3
  ) +
  geom_smooth(method = "lm", se = FALSE, colour = "darkgray") +
  geom_text_repel(aes(label = country)) + # Add country labels to points
  labs(
    title = "AI Diffusion and Average AI Job Salary",
    subtitle = "13 economies with matching diffusion and job-market data",
    caption = "Source: AI Diffusion Index (Q1 2026); AI Jobs Market Dataset (2025–2026)",
    x = "Q1 2026 AI Diffusion (%)",
    y = "Average AI Job Salary (USD)"
  ) +
  theme_minimal()

# Save the plot as a PNG file
ggsave("outputs/plot3.png", width = 10, height = 6, dpi = 300)

################################################################################################
# Visualisation 4: Singapore Salaries by Experience Level and Company Size
################################################################################################

# Filter Singapore jobs 
singapore_jobs <- ai_jobs %>%
  filter(country == "Singapore")

# Calculate average salary by company size and experience level
experience_company_raw <- singapore_jobs %>%
  group_by(company_size, experience_level) %>%
  summarise(mean_salary = mean(annual_salary_usd, na.rm = TRUE), n = n()) %>%
  arrange(company_size, experience_level)

# View the salary result before grouping 
experience_company_raw

# Combine company sizes into three broader groups
singapore_jobs$size_group <- ifelse(
  singapore_jobs$company_size %in% c("Startup (1-50)", "SME (51-500)"), "Startup/SME",
  ifelse(singapore_jobs$company_size == "Big Tech (FAANG+)", "Big Tech", "Mid-size/Enterprise")
)

# Calculate average salary by company group and experience level
experience_company <- singapore_jobs %>%
  group_by(size_group, experience_level) %>%
  summarise(mean_salary = mean(annual_salary_usd, na.rm = TRUE), n = n())

# Set the order of experience levels for plotting
experience_company$experience_level <- factor(
  experience_company$experience_level,
  levels = c("Entry (0-2 yrs)", "Mid (3-5 yrs)", "Senior (6-9 yrs)", "Lead (10+ yrs)")
)

experience_company

# Create line plot of average salary by experience level and company group
ggplot(experience_company, 
       mapping = aes(x = experience_level, y = mean_salary, color = size_group, group = size_group)) +
  geom_line(linewidth = 1) + 
  geom_point(size = 3) +
  scale_y_continuous(labels = scales::dollar) + # Format y-axis as currency
  labs(
    title = "Big Tech's Salary Lead Over Startups Widens With Experience",
    caption = "Source: AI Jobs Market Dataset (2025–2026)",
    subtitle = "Average annual AI salary in Singapore by experience and company type",
    x = "Experience Level", y = "Average Annual Salary (USD)", color = "Company Type"
  ) +
  theme_minimal()

# Save the plot as a PNG file
ggsave("outputs/plot4.png", width = 10, height = 6, dpi = 300)

################################################################################################
# Visualisation 5: LLM vs Non-LLM Roles - Average Salary Premium
################################################################################################

# Filter Singapore jobs and create a new variable to indicate LLM-specialised roles
singapore_llm <- singapore_jobs %>%
  mutate(
    llm_flag = factor(is_llm_role, levels = c(0, 1),
                      labels = c("Non-LLM AI Role", "LLM-Specialised Role")) # Create a new variable to indicate LLM-specialised roles
  ) %>%
  group_by(llm_flag) %>% # Group by the variable
  summarise(
    mean_salary = mean(annual_salary_usd, na.rm = TRUE),
    mean_premium = mean(ai_salary_premium_pct, na.rm = TRUE),
    mean_demand_growth = mean(demand_growth_yoy_pct, na.rm = TRUE),
    mean_experience = mean(years_of_experience, na.rm = TRUE),
    n_jobs = n()
  )

singapore_llm

# Create bar plot of average salary premium by LLM-specialised vs non-LLM roles
ggplot(data = singapore_llm, 
       mapping = aes(x = llm_flag, y = mean_premium, fill = llm_flag, color = llm_flag)) +
  geom_col(width = 0.6) +
  geom_text(
    aes(label = paste0(round(mean_premium, 1), "%")), # To display the percentage 
    vjust = -0.5, 
    lineheight = 1,
    fontface = "bold"
  ) +
  labs(
    title = "LLM Roles Command a Smaller Salary Premium",
    subtitle = "Average AI salary premium for LLM-specialised vs. other AI roles in Singapore",
    caption = "Source: AI Jobs Market Dataset (2025–2026)",
    x = NULL,
    y = "Average AI Salary Premium (%)",
    fill = NULL
  ) +
  theme_minimal() +
  theme(legend.position = "none") 

# Save the plot as a PNG file
ggsave("outputs/plot5.png", width = 10, height = 6, dpi = 300)

################################################################################################
# Visualisation 6: LLM vs Non-LLM Roles - Demand Growth
################################################################################################

# Create bar plot of average demand growth by LLM-specialised vs non-LLM roles
ggplot(data = singapore_llm, 
       mapping = aes(x = llm_flag, y = mean_demand_growth, fill = llm_flag, color = llm_flag)) +
  geom_col(width = 0.6) +
  geom_text(
    aes(label = paste0(round(mean_demand_growth, 1), "%")), # To display the percentage 
    vjust = -0.5, 
    lineheight = 1,
    fontface = "bold"
  ) +
  labs(
    title = "LLM Roles Are Growing Nearly Twice as Fast",
    subtitle = "Annual demand growth for LLM-specialised vs. other AI roles in Singapore",
    caption = "Source: AI Jobs Market Dataset (2025–2026)",
    x = NULL, 
    y = "Annual Growth in Demand (%)",
    fill = NULL
  ) +
  theme_minimal() +
  theme(legend.position = "none", panel.grid.major.y = element_blank())

# Save the plot as a PNG file
ggsave("outputs/plot6.png", width = 10, height = 6, dpi = 300)