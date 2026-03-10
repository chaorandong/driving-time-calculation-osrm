#####################################
####     01_PCCFconversion.R     ####
## Convert PCCF PC to PCCF+ format ##
###    Chaoran Dong 2025-03-31    ###
#####################################

# Will do the conversion for both PCCF2016 and PCCF2021
# Remove objects in current environment
rm(list = ls())

# Load package
library(readr)
library(tidyverse)

# Define the widths of different variables
column_widths <- c(6,3,2,4,7,70,3,3,3,1,7,2,4,5,4,1,8,3,1,11,13,1,1,30,1,1,8,8,1,3,1,1) 

# Load data - PCCF 2018 Aug
pccf_fwf_2016 <- read_fwf('01_data/PCCF_2016/pccfNat_fccpNat_082018.txt', col_positions = fwf_widths(column_widths))

#Names follow order of PCCF Reference Guide (PCCF_202011-eng.pdf); some names include additional "_" ; "DAuid" renamed to "PRCDDA" to match CIMD nomenclature
column_names <- c("Postal_code", "FSA", "PR", "CDuid", "CSDuid", "CSDname", "CSDtype", "CCScode", "SAC", "SACtype", "CTname","ER", "DPL", "FED13iud", "POP_CNTR_RA", "POP_CNTR_RA_type", "DAuid", "Dissemination_block", "Rep_Pt_Type", "LAT", "LONG", "SLI","PCtype", "Comm_Name", "DMT", "H_DMT", "Birth_Date", "Ret_Date", "PO", "QI", "Source", "POP_CENTR_RA_SIZE_CLASS")

names(pccf_fwf_2016) = column_names

glimpse(pccf_fwf_2016)

# Convert to csv file
write.csv(pccf_fwf_2016, file = "01_data/PCCF_2016_full.csv", row.names = FALSE)

# Filter ON data only
pccf_fwf_2016_on <- pccf_fwf_2016 %>%
  filter(PR == 35)

write.csv(pccf_fwf_2016_on, file = "01_data/PCCF_2016_ON.csv", row.names = FALSE)

# Find distinct records
# pccf_fwf_2016_on_filtered <- pccf_fwf_2016_on %>%
#   filter(SLI == 1) %>%
#   group_by(Postal_code) %>%
#   filter(n() > 2) %>%
#   ungroup()

pccf_fwf_2016_on <- pccf_fwf_2016_on %>%
  distinct(Postal_code, .keep_all = T)

# Convert the ON data to the form required by PCCF+: ID and Postal Code
pccf_fwf_2016_on <- pccf_fwf_2016_on %>%
  mutate(ID = row_number())

pccf_conversion_2016 <- pccf_fwf_2016_on %>%
  select(ID, Postal_code) %>%
  rename(PCODE = Postal_code)


head(pccf_conversion_2016)

# Export the data
write.csv(pccf_conversion_2016, file = "01_data/PCCF_Plus_input_2016.csv", row.names = FALSE)

# # Load data - PCCF 2023 Dec
pccf_fwf_2021 <- read_fwf('01_data/PCCF_2021/PCCF_FCCP_V2312_2021.txt', col_positions = fwf_widths(column_widths))

names(pccf_fwf_2021) = column_names

glimpse(pccf_fwf_2021)

# Convert to csv file
write.csv(pccf_fwf_2021, file = "01_data/PCCF_2021_full.csv", row.names = FALSE)

# Filter ON data only
pccf_fwf_2021_on <- pccf_fwf_2021 %>%
  filter(PR == 35)

write.csv(pccf_fwf_2021_on, file = "01_data/PCCF_2021_ON.csv", row.names = FALSE)

# Find the distinct record
pccf_fwf_2021_on <- pccf_fwf_2021_on %>%
  distinct(Postal_code, .keep_all = T)

# Convert the ON data to the form required by PCCF+: ID and Postal Code
pccf_fwf_2021_on <- pccf_fwf_2021_on %>%
  mutate(ID = row_number())

pccf_conversion_2021 <- pccf_fwf_2021_on %>%
  select(ID, Postal_code) %>%
  rename(PCODE = Postal_code)


head(pccf_conversion_2021)

# Export the data
write.csv(pccf_conversion_2021, file = "01_data/PCCF_Plus_input_2021.csv", row.names = FALSE)

