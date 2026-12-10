# Raw Field Mapping — GarageFlow Phase II

Every source column is accounted for below. No source field is silently discarded.

| Raw CSV field | Target table | Target column(s) | Reason / handling | Phase IV conversion note |
|---|---|---|---|---|
| `event_id` | FAULT_EVENT | `event_id` | Keep as event primary key | Text identifier |
| `vehicle_id` | VEHICLE | `vehicle_id` | Keep as vehicle identifier; FK from FAULT_EVENT | Text identifier |
| `model_id` | VEHICLE_MODEL | `model_id` | Keep as model identifier; FK from VEHICLE | Text identifier |
| `vehicle_type` | VEHICLE_MODEL | `vehicle_type` | Model descriptor | Text |
| `fuel_type` | VEHICLE_MODEL | `fuel_type` | Model descriptor | Text |
| `fault_code` | FAULT_TYPE | `fault_code` | Fault type key; FK from FAULT_EVENT and related-fault table | Text identifier |
| `fault_system` | FAULT_TYPE | `fault_system` | Fault descriptor | Text |
| `fault_category` | FAULT_TYPE | `fault_category` | Fault descriptor | Text |
| `fault_name` | FAULT_TYPE | `fault_name` | Fault descriptor | Text |
| `fault_description_raw` | FAULT_EVENT | `fault_description_raw` | Event-specific source description | Text; preserve source language |
| `occurrence_date` | FAULT_EVENT | `occurrence_date` | Event date | Convert/validate as DATE in implementation |
| `mileage_at_fault` | FAULT_EVENT | `mileage_at_fault` | Mileage at event | NUMBER/integer |
| `severity` | FAULT_EVENT | `severity` | Severity score | NUMBER/integer |
| `difficulty` | FAULT_EVENT | `difficulty` | Difficulty score | NUMBER/integer |
| `common_mileage` | FAULT_TYPE | `common_mileage` | Typical mileage associated with fault type | NUMBER/integer |
| `typical_season` | FAULT_TYPE | `typical_season` | Typical season for fault type | Text |
| `required_tool` | TOOL + FAULT_EVENT_TOOL | `tool_name + event_id/tool_id` | Split semicolon-separated values into one row per tool association | Split text on semicolon; preserve names |
| `is_compound` | FAULT_EVENT | `is_compound` | Event flag | NUMBER/boolean convention to be decided in Phase IV |
| `related_faults` | FAULT_EVENT_RELATED_FAULT | `related_fault_code` | Split semicolon-separated fault codes into one row per relationship; NULL means no supplied related code | Split text on semicolon; FK to FAULT_TYPE |
| `vehicle_age_at_fault` | FAULT_EVENT | `vehicle_age_at_fault` | Vehicle age at event | NUMBER decimal |
| `temperature_celsius` | FAULT_EVENT | `temperature_celsius` | Temperature measurement; nullable | NUMBER decimal; preserve NULL |
| `pressure_kpa` | FAULT_EVENT | `pressure_kpa` | Pressure measurement; nullable | NUMBER decimal; preserve NULL |
| `engine_rpm` | FAULT_EVENT | `engine_rpm` | Engine speed measurement; nullable | NUMBER decimal; preserve NULL |
| `temp_trend_1h` | FAULT_EVENT | `temp_trend_1h` | Temperature trend indicator | NUMBER decimal |
| `temp_trend_24h` | FAULT_EVENT | `temp_trend_24h` | Temperature trend indicator | NUMBER decimal |
| `pressure_trend_1h` | FAULT_EVENT | `pressure_trend_1h` | Pressure trend indicator | NUMBER decimal |
| `rpm_variance` | FAULT_EVENT | `rpm_variance` | RPM variance indicator | NUMBER decimal |
| `mileage_ratio` | FAULT_EVENT | `mileage_ratio` | Mileage ratio indicator | NUMBER decimal |
| `age_mileage_interaction` | FAULT_EVENT | `age_mileage_interaction` | Derived interaction indicator supplied by source | NUMBER decimal |
| `seasonal_risk_score` | FAULT_EVENT | `seasonal_risk_score` | Seasonal risk score supplied by source | NUMBER decimal |
| `system_degradation_index` | FAULT_EVENT | `system_degradation_index` | System degradation index supplied by source | NUMBER decimal |
| `owner_type` | VEHICLE | `owner_type` | Vehicle owner/use category | Text |
| `primary_route` | VEHICLE | `primary_route` | Vehicle's primary route category | Text |
