# 🎬 Amazon Prime Video — Content Analytics Dashboard

An end-to-end data analytics project that turns a raw **9,668-title Amazon Prime Video dataset** into an interactive **Power BI dashboard**, styled in the Prime Video look and feel. The pipeline goes from raw CSV → **SQL cleaning in MySQL** → **Power BI visualisation**.

![Dashboard Preview](Screentshots/Amazon_Prime_Video_Analytics.png)

---

## 📌 Project Overview

Streaming platforms add thousands of titles every year. This project answers questions like:

- How is the catalogue split between **movies and TV shows**?
- Which **genres** and **ratings** dominate the platform?
- How has content added to the platform changed **over time**?
- Which **countries** and **release years** contribute the most titles?

## 🔑 Key Insights

| Metric | Finding |
|---|---|
| Total titles analysed | **9,668** |
| Movies | **7,814** |
| TV Shows | **1,854** |
| Content growth | A clear **content boom in 2021** |
| Genres & ratings | Trends visualised on the dashboard (see screenshots) |

> Add 2–3 more insights here after a final look at your dashboard (top genre, most common rating, top country, etc.).

## 🛠️ Tech Stack

| Layer | Tool |
|---|---|
| Database & cleaning | **MySQL** |
| Visualisation | **Power BI Desktop** |
| Data source | Amazon Prime Video titles dataset (CSV) |

## 🔄 Project Workflow

1. **Data collection** — raw Prime Video titles dataset (`dataset/`)
2. **Data cleaning (SQL)** — handled nulls, fixed data types, split multi-value columns, removed duplicates, standardised text (`sql/`)
3. **Data modelling** — loaded the cleaned table from MySQL into Power BI
4. **Dashboard design** — KPI cards, genre/rating charts, year-wise trends, slicers, Prime-themed colours (`dashboard/`)

## 📂 Repository Structure

```
amazon-prime-video-analytics/
│
├── dashboard/
│   └── amazon_prime.pbix        # Power BI dashboard file
├── dataset/
│   └── <amazon_prime_cleaned>.csv   # Cleaned dataset
    └── <amazon_prime_raw>.csv       # Raw dataset
├── sql/
│   └── <amazon_prime_analysis>.sql      # MySQL cleaning & analysis queries
├── Screenshots/
│   ├── Amazon_Prime_Video_Analytics.png   # Dashboard screenshots used in this README
│   └── ...
├── .gitignore
└── README.md
```

## ▶️ How to Run This Project

**Prerequisites:** MySQL Server + Workbench, Power BI Desktop (Windows)

1. **Clone the repo**
   ```bash
   git clone https://github.com/likhithajami09/amazon-prime-video-analytics.git
   cd amazon-prime-video-analytics
   ```
2. **Create the database & load the data** — import the CSV from `dataset/` into MySQL (Workbench → Table Data Import Wizard).
3. **Run the SQL scripts** in `sql/` to clean the data.
4. **Open the dashboard** — open `dashboard/amazon_prime.pbix` in Power BI Desktop. If prompted, update the data source to point to your local MySQL instance and click **Refresh**.

## 🧹 SQL Highlights

Add a short snippet or two of your best queries here, for example:

```sql
-- Example: movies vs TV shows
SELECT type, COUNT(*) AS total_titles
FROM prime_titles
GROUP BY type;
```

## 🎥 Demo

📹 **Project walkthrough video:** [Watch here](https://lnkd.in/p/dpX3UNku)

## 📸 Screenshots

| Overview |
|---|---|
| ![Overview](Screenshots/Amazon_Prime_Video_Analytics.png) 

## 🚀 Future Improvements

- Add IMDb scores/revenue data for deeper analysis
- Compare with other platforms (Netflix, Disney+)
- Publish the report to Power BI Service

## 👩‍💻 Author

**Likhitha Jami** — Data Analyst | AI/ML Engineer | Business Analyst

📫 [likhithajami09@gmail.com](mailto:likhithajami09@gmail.com) · 🐙 [GitHub](https://github.com/likhithajami09)

⭐ If you found this project useful, consider giving it a star!
