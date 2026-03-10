#################################
##        OSRM Analysis      ####
##         2024-10-31.         ##
#################################

# Remove objects in the environment
rm(list = ls())

# Load packages
library(tidyverse)
library(readxl)
library(osrm)

# Set OSRM environment
options(osrm.server = "http://localhost:5001/")
options(osrm.profile = "car") # Only consider driving time and distance

## Facility information preparation ####

# Load facility information (postal code, latitude, longitude, and facility name)
dt_geoinfo_fac <- read_xlsx("01_data/on_cp_coord_fac.xlsx")

# Rename the columns
colnames(dt_geoinfo_fac) <- c("FACILITY","POSTALCODE","lon","lat")

head(dt_geoinfo_fac)

# Export as csv file
write.csv(dt_geoinfo_fac, file = "01_data/on_fac_pc_lon_lat.csv", row.names = FALSE)

## ON postal code preparation ####
## 2021 PCCF+ ####
# Load ON postal codes
dt_geoinfo_res_21 <- read.csv("01_data/dat_out_2021_clean.csv", header = TRUE)
# 289728 records

dt_geoinfo_res_21_na <- dt_geoinfo_res_21 %>%
  filter(is.na(Long) | is.na(Lat))
# 7353 records

# Export records with missing values for later checking
write.csv(dt_geoinfo_res_21_na, file = "01_data/healthdat_out_na_21.csv", row.names = FALSE)

# Removes the NAs in residential coordinates
dt_geoinfo_res_21 <- dt_geoinfo_res_21 %>% 
  filter(!is.na(Long) & !is.na(Lat))
# 282375 records

write.csv(dt_geoinfo_res_21, file = "01_data/healthdat_out_nona_21.csv", row.names = FALSE)

# Keep only postal codes, longitude and latitude
dt_geoinfo_res_21 <- dt_geoinfo_res_21 %>%
  select(PCODE, Long, Lat)

# head(dt_geoinfo_res_21)

# Rename the columns
colnames(dt_geoinfo_res_21) <- c("PostalCode","lon","lat")

# Create two data frames that include only the coordinates information
dt_coord_fac <- dt_geoinfo_fac[,c("lon","lat")]
dt_coord_res_21 <- dt_geoinfo_res_21[,c("lon","lat")]

# head(dt_coord_fac)
# head(dt_coord_res_21)

# Batch analyses ####
# Since there's a large number of origins, I will split them into smaller batches and apply batch processing. 

source("03_functions/01_batch_analysis.R")

# Some preparation work
# Convert dt_coord_fac from tibble to data frame
dt_coord_fac <- as.data.frame(dt_coord_fac)
dt_geoinfo_fac <- as.data.frame(dt_geoinfo_fac)

batch_size <- 100 # Size of batch
num_batches_21 <- ceiling(nrow(dt_coord_res_21)/batch_size) # Total number of batches

# Create empty lists to store results
results.distance_21 <- list()
results.duration_21 <- list()

# Start analyses for distance and duration calculation
# # First calculate distance matrix
for (i in 1:num_batches_21){
  batch_start <- ((i-1)*batch_size) + 1
  batch_end <- min(i * batch_size, nrow(dt_coord_res_21))
  
  origins_batch_21 <- dt_coord_res_21[batch_start:batch_end,]
  # Get distance results
  results.distance_21[[i]] <- calculate_travel_matrix(origins_batch_21,dt_coord_fac,output_type = "distance")
}

# Next duration matrix
for (i in 1:num_batches_21){
  batch_start <- ((i-1)*batch_size) + 1
  batch_end <- min(i * batch_size, nrow(dt_coord_res_21))
  
  origins_batch_21 <- dt_coord_res_21[batch_start:batch_end,]
  # Get duration results
  results.duration_21[[i]] <- calculate_travel_matrix(origins_batch_21,dt_coord_fac,output_type = "duration")
}


# Export results ####
# Since I have large lists with ~3000 elements of distance/duration matrices, I want to bind them together and convert it into a data frame.

# For a wide format
matrix_distance_wide_21 <- do.call(rbind, results.distance_21)
df_distance_wide_21 <- as.data.frame(matrix_distance_wide_21)

head(df_distance_wide_21)

# Convert it to long format data frame
# Change the column names of wide data frame
colnames(df_distance_wide_21) <- dt_geoinfo_fac[,2]
# The row names as well
rownames(df_distance_wide_21) <- dt_geoinfo_res_21[,1]

df_distance_wide_21 <- df_distance_wide_21 %>%
  rownames_to_column(var = "POSTALCODE_RES")
head(df_distance_wide_21)

df_distance_long_21 <- df_distance_wide_21 %>%
  pivot_longer(
    cols = -POSTALCODE_RES,
    names_to = "POSTALCODE_FAC",
    values_to = "DISTANCE"
  )

head(df_distance_long_21)

# Repeat the above steps for the duration list
# For a wide format
matrix_duration_wide_21 <- do.call(rbind, results.duration_21)
df_duration_wide_21 <- as.data.frame(matrix_duration_wide_21)

head(df_duration_wide_21)

# Convert it to long format data frame
# Change the column names of wide data frame
colnames(df_duration_wide_21) <- dt_geoinfo_fac[,2]
# The row names as well
rownames(df_duration_wide_21) <- dt_geoinfo_res_21[,1]

df_duration_wide_21 <- df_duration_wide_21 %>%
  rownames_to_column(var = "POSTALCODE_RES")
head(df_duration_wide_21)

df_duration_long_21 <- df_duration_wide_21 %>%
  pivot_longer(
    cols = -POSTALCODE_RES,
    names_to = "POSTALCODE_FAC",
    values_to = "DURATION"
  )

head(df_duration_long_21)

# Save the four dataframe into RDS format forr future use
saveRDS(df_distance_wide_21, file = "01_data/osrm_distance_wide_21.rds")
saveRDS(df_distance_long_21, file = "01_data/osrm_distance_long_21.rds")
saveRDS(df_duration_wide_21, file = "01_data/osrm_duration_wide_21.rds")
saveRDS(df_duration_long_21, file = "01_data/osrm_duration_long_21.rds")

# Create a dataframe that has both duration and distance
df_travel_long_21 <- inner_join(df_duration_long_21, df_distance_long_21, by = c("POSTALCODE_RES","POSTALCODE_FAC"))
head(df_travel_long_21)

# Save the data
saveRDS(df_travel_long_21, file = "01_data/osrm_travel_long_21.rds")

## 2016 PCCF+ ####
# Load ON postal codes
dt_geoinfo_res_16 <- read.csv("01_data/dat_out_2016_clean.csv", header = TRUE)
# 282614 records

dt_geoinfo_res_16_na <- dt_geoinfo_res_16 %>%
  filter(is.na(Long) | is.na(Lat))
# 7575 records

# Export records with missing values
write.csv(dt_geoinfo_res_16_na, file = "01_data/healthdat_out_na_16.csv", row.names = FALSE)

# Removes the NAs in residential coordinates
dt_geoinfo_res_16 <- dt_geoinfo_res_16 %>% 
  filter(!is.na(Long) & !is.na(Lat))
# 275039 records

write.csv(dt_geoinfo_res_16, file = "01_data/healthdat_out_nona_16.csv", row.names = FALSE)

# Keep only postal codes, longitude and latitude
dt_geoinfo_res_16 <- dt_geoinfo_res_16 %>%
  select(PCODE, Long, Lat)

head(dt_geoinfo_res_16)

# Rename the columns
colnames(dt_geoinfo_res_16) <- c("PostalCode","lon","lat")

# Create two data frames that include only the coordinates information
dt_coord_res_16 <- dt_geoinfo_res_16[,c("lon","lat")]

head(dt_coord_fac)
head(dt_coord_res_16)

# Batch analyses ####

# Some preparation work
num_batches_16 <- ceiling(nrow(dt_coord_res_16)/batch_size) # Total number of batches

results.distance_16 <- list()
results.duration_16 <- list()

# Start analyses for distance and duration calculation
# # First calculate distance matrix
for (i in 1:num_batches_16){
  batch_start <- ((i-1)*batch_size) + 1
  batch_end <- min(i * batch_size, nrow(dt_coord_res_16))
  
  origins_batch_16 <- dt_coord_res_16[batch_start:batch_end,]
  # Get distance results
  results.distance_16[[i]] <- calculate_travel_matrix(origins_batch_16,dt_coord_fac,output_type = "distance")
}

# Next duration matrix
for (i in 1:num_batches_16){
  batch_start <- ((i-1)*batch_size) + 1
  batch_end <- min(i * batch_size, nrow(dt_coord_res_16))
  
  origins_batch_16 <- dt_coord_res_16[batch_start:batch_end,]
  # Get duration results
  results.duration_16[[i]] <- calculate_travel_matrix(origins_batch_16,dt_coord_fac,output_type = "duration")
}

# Export results ####
# Since I have large lists with ~3000 elements of distance/duration matrices, I want to bind them together and convert it into a data frame.

# For a wide format
matrix_distance_wide_16 <- do.call(rbind, results.distance_16)
df_distance_wide_16 <- as.data.frame(matrix_distance_wide_16)

head(df_distance_wide_16)

# Convert it to long format data frame
# Change the column names of wide data frame
colnames(df_distance_wide_16) <- dt_geoinfo_fac[,2]
# The row names as well
rownames(df_distance_wide_16) <- dt_geoinfo_res_16[,1]

df_distance_wide_16 <- df_distance_wide_16 %>%
  rownames_to_column(var = "POSTALCODE_RES")
head(df_distance_wide_16)

df_distance_long_16 <- df_distance_wide_16 %>%
  pivot_longer(
    cols = -POSTALCODE_RES,
    names_to = "POSTALCODE_FAC",
    values_to = "DISTANCE"
  )

head(df_distance_long_16)

# Repeat the above steps for the duration list
# For a wide format
matrix_duration_wide_16 <- do.call(rbind, results.duration_16)
df_duration_wide_16 <- as.data.frame(matrix_duration_wide_16)

head(df_duration_wide_16)

# Convert it to long format data frame
# Change the column names of wide data frame
colnames(df_duration_wide_16) <- dt_geoinfo_fac[,2]
# The row names as well
rownames(df_duration_wide_16) <- dt_geoinfo_res_16[,1]

df_duration_wide_16 <- df_duration_wide_16 %>%
  rownames_to_column(var = "POSTALCODE_RES")
head(df_duration_wide_16)

df_duration_long_16 <- df_duration_wide_16 %>%
  pivot_longer(
    cols = -POSTALCODE_RES,
    names_to = "POSTALCODE_FAC",
    values_to = "DURATION"
  )

head(df_duration_long_16)

# Save the four dataframe into RDS format forr future use
saveRDS(df_distance_wide_16, file = "01_data/osrm_distance_wide_16.rds")
saveRDS(df_distance_long_16, file = "01_data/osrm_distance_long_16.rds")
saveRDS(df_duration_wide_16, file = "01_data/osrm_duration_wide_16.rds")
saveRDS(df_duration_long_16, file = "01_data/osrm_duration_long_16.rds")

# Create a dataframe that has both duration and distance
df_travel_long_16 <- inner_join(df_duration_long_16, df_distance_long_16, by = c("POSTALCODE_RES","POSTALCODE_FAC"))
head(df_travel_long_16)

# Save the data
saveRDS(df_travel_long_16, file = "01_data/osrm_travel_long_16.rds")

# # Validation with random samples
# # Randomly select records and compare the results with Google Maps search results.