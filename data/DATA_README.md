# ABC Foods — Consumer Goods Dataset (India)

Synthetic sample data for ABC Foods — India's leading packaged snacks & sweets company.

## Directory Structure

```
data/
├── sfa/
│   ├── product_master.json        # 15 ABC Foods SKUs across 5 Indian snack/sweet categories
│   ├── store_data.json            # 8 stores in 5 Indian cities, 4 regions, 8 sales reps
│   └── historical_sales.json      # Weekly & monthly sales (INR), SKU velocity, seasonal trends
├── planogram/
│   ├── planogram_layouts.json     # 3 reference planograms with shelf-level detail + audit log
│   └── shelf_images_metadata.json # 5 field-captured image records with AI compliance analysis
└── competitor/
    └── competitor_products.json   # 7 Indian competitor brands, 12 SKUs, pricing comparison
```

## Dataset Summary

| Domain | File | Key Fields |
|--------|------|-----------|
| SFA | product_master.json | SKU ID, barcode, category, MRP (INR), planogram facings, shelf life |
| SFA | store_data.json | Store tier, Indian city/state, region, sales rep, visit frequency |
| SFA | historical_sales.json | Weekly units/revenue (INR), promo flags, OOS hours, seasonal uplifts |
| Planogram | planogram_layouts.json | Shelf levels, facings, hero SKUs, compliance audit log |
| Planogram | shelf_images_metadata.json | GPS, AI compliance score, OOS & competitor intrusion detection |
| Competitor | competitor_products.json | Brand threat level, INR pricing vs ABC, store distribution |

## Key Entities

**Products (5 Categories)**
- Potato Snacks: Classic Salted Wafers, Masala Wafers, Cream & Onion Chips, Potato Sticks
- Namkeen: Aloo Bhujia, Moong Dal, Khatta Meetha Mix, Thin Sev
- Indian Sweets: Soan Papdi, Gulab Jamun, Besan Laddoo, Kaju Katli Gift Box
- Biscuits & Cookies: Butter Cream Biscuits, Glucose Biscuits
- Extruded Snacks: Masala Puffs

**Stores (8 locations across India)**
- West: Andheri Mumbai, Bandra Mumbai, CG Road Ahmedabad
- North: Connaught Place Delhi, Lajpat Nagar Delhi
- South: Koramangala Bengaluru, T. Nagar Chennai
- East: Park Street Kolkata

**Competitors**
Haldiram's, Bikaji Foods, Lay's (PepsiCo), Bingo! (ITC), Parle Products, Britannia, Kurkure (PepsiCo)

**Currency**: INR | **Sales Period**: Jan 2025 – Mar 2026
