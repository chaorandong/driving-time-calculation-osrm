#################################
##  Batch analysis for OSRM  ####
##         2024-10-31.         ##
#################################

# Load packages
library(osrm)


# Create a function for batch processing
calculate_travel_matrix <- function(origins_batch, destinations, output_type){
  # Ensure output_type is either "distance" or "duration"
  
  if (!output_type %in% c("distance","duration")){
    stop("output_type must be either `distance` or `duration`")
  }
  
  # Return the specified output type matrix
  if (output_type == "distance"){
    # Calculate the distance matrix for the batch
    result <- osrmTable(src = origins_batch, dst = destinations, measure = "distance")
    return(result$distances) # Distance in meters
  } else { # Calculate the duration matrix for the batch
    result <- osrmTable(src = origins_batch, dst = destinations, measure = "duration")
    return(result$durations) # Travel time in seconds
  }
  
}