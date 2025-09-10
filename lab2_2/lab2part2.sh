#!/bin/bash
    sender_email="sender@dev.com"
    csv_file="/home/iu/arismonx/cos3105/lab2_2/fileEmail.csv"
    while IFS='|' read -r id email subject body category sent
    do

        json_data="{
        \"from\": {\"email\": \"$sender_email\"},
        \"to\": [{\"email\": \"$email\"}],
        \"subject\": \"$subject\",
        \"text\": \"$body\"
        }"

        curl --location --request POST \
        'https://sandbox.api.mailtrap.io/api/send/3996807' \
        --header 'Authorization: Bearer <api key>' \
        --header 'Content-Type: application/json' \
        --data-raw "$json_data" > /dev/null 2>&1
        
        echo "$(date): Email sent to $email"
    
    done < "$csv_file"

exit 0