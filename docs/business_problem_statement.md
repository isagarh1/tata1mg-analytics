# Business Problem Statement

## Context

This independent case study models a digital healthcare platform with
pharmacy orders, express medicine delivery, and diagnostic
home-collection operations. The dataset is simulated. The analysis is
designed to demonstrate how a Data Analyst can translate operational and
commercial questions into SQL outputs and management-facing Power BI
reporting.

## Business objective

Build a consistent analytical view that helps management understand:

-   Pharmacy demand, revenue, and acquisition-channel value.
-   Regional sales performance and product availability exposure.
-   Customer value associated with cheaper generic substitutions.
-   Express delivery service-level performance and time-of-day
    bottlenecks.
-   Diagnostic booking demand patterns and collection-team productivity.

## Scope

### Pharmacy and commercial analytics

-   October 2026 order and delivered-revenue performance.
-   City-level order concentration.
-   Fever & Cold seasonal sales comparison for September--October 2025
    and September--October 2026.
-   Fever & Cold stockout exposure during September--October 2026.
-   Estimated customer savings from cheaper generic substitutions by
    category.
-   Average order value by acquisition channel.

### Express delivery analytics

-   Share of completed Express orders delivered after the 60-minute
    threshold, by city.
-   Average Express delivery time by city.
-   Average Express delivery time by order placement hour for Pune.

### Diagnostics analytics

-   Weekly Fever Panel bookings by laboratory city from August 2026.
-   Week-over-week growth screening: more than 50% growth and at least
    15 bookings.
-   Phlebotomist ranking by completed collections, using DENSE_RANK and
    retaining ties.

## Business questions and expected outputs

  --------------------------------------------------------------------------
  ID                Business question Grain of analysis   Dashboard
                                                          treatment
  ----------------- ----------------- ------------------- ------------------
  Q1                What were total   Month               Executive Overview
                    orders, delivered                     
                    orders, delivered                     
                    revenue,                              
                    delivered AOV,                        
                    and delivered                         
                    order rate in                         
                    October 2026?                         

  Q2                Which 10 cities   City                Executive Overview
                    generated the                         
                    most orders, and                      
                    what share of all                     
                    orders did each                       
                    represent?                            

  Q3                What percentage   City                Operations &
                    of completed                          Service
                    Express orders                        Performance
                    exceeded 60                           
                    minutes, by city?                     

  Q4                How did Fever &   Region and          Pharmacy &
                    Cold sales in     comparison period   Commercial
                    Sep--Oct 2026                         Performance
                    compare with                          
                    Sep--Oct 2025 by                      
                    region?                               

  Q5                Which laboratory  City-week           Weekly trend is
                    cities had weekly                     shown;
                    Fever Panel                           qualifying-spike
                    booking increases                     highlighting
                    greater than 50%,                     requires final
                    with at least 15                      verification
                    bookings?                             

  Q6                Which Fever &     City-product        Pharmacy &
                    Cold products                         Commercial
                    were out of stock                     Performance
                    in Sep--Oct 2026,                     
                    and how many                          
                    orders and units                      
                    were affected by                      
                    city?                                 

  Q7                Who were the top  City-phlebotomist   SQL analysis only;
                    three                                 no dashboard
                    phlebotomists in                      visual by decision
                    each city by                          
                    completed                             
                    collections,                          
                    retaining ties?                       

  Q8                By category, how  Product category    Pharmacy &
                    many items                            Commercial
                    switched to a                         Performance
                    cheaper generic,                      
                    what percentage                       
                    switched, and                         
                    what was the                          
                    estimated saving?                     

  Q9                During which Pune Hour of day, Pune   Operations &
                    order-placement                       Service
                    hours were                            Performance
                    average Express                       
                    delivery times                        
                    highest?                              

  Q10               Which acquisition Acquisition channel Executive Overview
                    channel had the                       
                    highest average                       
                    order value?                          
  --------------------------------------------------------------------------

## Out of scope

-   Live or actual Tata 1mg operational reporting.
-   Consultation performance; `consultations_sorted.csv` is not used in
    the current eight-table model.
-   A dashboard visual for Q7; the SQL result remains part of the
    analytical work.
-   Claims about realized customer savings; the generic-savings metric
    is an estimate based on the selected catalogue-price baseline.
