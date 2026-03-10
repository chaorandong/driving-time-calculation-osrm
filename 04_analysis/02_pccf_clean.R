###################################
##     Clean PCCF+ output      ####
##          2024-10-28.          ##
##        Update: 2024-11-01     ##
## Only keep unique postal codes ##
###################################

# Remove objects in the environment
rm(list = ls())

# Load packages
library(tidyverse)


# Load data
# 2021 PCCF+ 8A output
pccf_2021_output <- read.csv("01_data/2021_8A/healthdat_out.csv")
# 436777 records (including duplicate records)
# 293793 records (unique postal codes)

# Remove records with error or warning link type (nature of problem)
# == Remove records with Link >= 5

pccf_2021_output <- pccf_2021_output %>%
  filter(Link >= 5)
# 280905 records

head(pccf_2021_output)

# Keep required variables only: 
# ID, postal codes, DA unique identifier, CSD unique identifier, CSD name, statistical area classification code, statistical area classification type, population centre/rural area type, population centre/rural area class, latitude, longtitude, Neighbourhood before tax income per single person equivalent, Neighbourhood after tax income per single person equivalent, Neighbourhood income quintile before tax (in CMA/CA), Neighbourhood income quintile after tax (in CMA/CA)
pccf_2021_output <- pccf_2021_output %>%
  select(ID, PCODE, DAuid, CSDuid, CSDname, SACcode, SACtype, PopCtrRAtype, PopCtrRAclass, Lat, Long, BTIPPE, ATIPPE, QABTIPPE, QAATIPPE)

# Export the dataset
write.csv(pccf_2021_output, file = "01_data/2021_8A/dat_out_2021_clean.csv", row.names = FALSE)


# Load data
# 2016 PCCF+ 7D output
pccf_2016_output <- read.csv("01_data/2016_7D/healthdat2016_out.csv")
# 436777 records records (including duplicate records)

pccf_2016_output <- pccf_2016_output %>%
  distinct()
# 293793 records (unique postal codes)

# Remove records with error or warning link type (nature of problem)
# == Remove records with Link >= 5
pccf_2016_output <- pccf_2016_output %>%
  filter(Link >= 5)
# 274479 records

head(pccf_2016_output)

# Keep required variables only: 
# ID, postal codes, DA unique identifier, CSD unique identifier, CSD name, statistical area classification code, statistical area classification type, population centre/rural area type, population centre/rural area class, latitude, longtitude, Neighbourhood before tax income per single person equivalent, Neighbourhood after tax income per single person equivalent, Neighbourhood income quintile before tax (in CMA/CA), Neighbourhood income quintile after tax (in CMA/CA)
pccf_2016_output <- pccf_2016_output %>%
  select(ID, PCODE, DAuid, CSDuid, CSDname, SACcode, SACtype, PopCtrRAtype, PopCtrRAclass, Lat, Long, BTIPPE, ATIPPE, QABTIPPE, QAATIPPE)

# Export the dataset
write.csv(pccf_2016_output, file = "01_data/2016_7D/dat_out_2016_clean.csv", row.names = FALSE)
