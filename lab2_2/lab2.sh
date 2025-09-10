#!/bin/bash

#function
csv_file="fileEmail.csv"
function addNewEmail(){
    num=1

    if [[ ! -s "$csv_file" ]]; then
        echo "ID|EMAIL|SUBJECT|BODY|CATEGORY|SENT" > "$csv_file"
    fi

    last_id=$(tail -n 1 "$csv_file" | cut -d'|' -f1)

    if [[ "$last_id" =~ ^[0-9]+$ ]]; then
        next_id=$((last_id + 1))
    else
        next_id=1
    fi

    while ((num != 0)); do
        email="$(whiptail --inputbox "Enter Email Address" 20 60  3>&1 1>&2 2>&3)"
        email_status=$?
        if [[ $email_status != 0 ]]; then
            break
        elif [[ -z "$email" ]]; then 
            whiptail --msgbox "Error: Email cannot be empty."  0 0
        elif ! [[ "$email" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,4}$ ]]; then
            whiptail --msgbox "Error: Invalid email format." 0 0
        elif grep "|$email|" "$csv_file"; then
            whiptail --msgbox "Error: The email '$email' already exists."  0 0
        else
            subject="$(whiptail --inputbox "Enter Email Subject" 20 60  3>&1 1>&2 2>&3)"
            subject_status=$?
            if [[ $subject_status != 0 ]]; then
                break
            fi

            body="$(whiptail --inputbox "Enter Email Body" 20 60 3>&1 1>&2 2>&3)"
             body_status=$?
            if [[ $body_status != 0 ]]; then
                break
            fi

            category="$(whiptail \
                --radiolist "Select Category" 20 60 4 \
                "Personal" "" 1 \
                "Work" "" 0 \
                "Marketing" "" 0 \
                "Newsletter" "" 0\
                3>&1 1>&2 2>&3)"
        
            category_status=$?
            if [[ $category_status != 0 ]]; then
                break
            fi
            sent=0
            echo "$next_id|$email|$subject|$body|$category|$sent" >> "$csv_file"
            whiptail --msgbox "Record with ID $next_id added successfully." 0 0
            num=0
        fi 
    done
}

function viewAllEmails(){
    whiptail --textbox "$csv_file" 20 60 --scrolltext
}

function editEmail(){
    num=1
    while ((num != 0)); do
        id="$(whiptail --inputbox "Enter id you want to edit." 20 60  3>&1 1>&2 2>&3)"
        if [ $? != 0 ]; then
            break
        fi

        record=$(grep "^$id|" "$csv_file")

        if [[ -n "$record" ]]; then

            current_email=$(echo "$record" | cut -d'|' -f2)
            while ((num != 0)); do
                new_email="$(whiptail --inputbox "Editing ID: $id\nEnter new email" 20 60 "$current_email" 20 60  3>&1 1>&2 2>&3)"
                if [ $? != 0 ]; then
                    break
                elif [[ -z "$new_email" ]]; then 
                    whiptail --msgbox "Error: Email cannot be empty."  0 0
                elif ! [[ "$new_email" =~ ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,4}$ ]]; then
                    whiptail --msgbox "Error: Invalid email format." 0 0
                elif [[ "$new_email" != "$current_email" && -n "$(grep -E "^[^|]*\|[^|]*$new_email\|" "$csv_file")" ]]; then
                     whiptail --msgbox "Error: The email '$new_email' already exists." 0 0
                else
                    # sed -i "s/^[^|]*/$new_email/" fileEmail.csv
                    sed -i "/^$id|/s/|[^|]*/|$new_email/" "$csv_file"
                    whiptail --msgbox "Edit Complete!"  0 0
                    num=0
                    break 2
                fi
            done
        else 
            whiptail --msgbox "Error: id '$id' not found!"  0 0
        fi
    done
}

function deleteEmail(){
    id="$(whiptail --inputbox "Enter id you want to delete." 20 60  3>&1 1>&2 2>&3)"
    if [ $? != 0 ]; then
        return
    fi
    delete_line=$(grep -n "^$id|" "$csv_file" | cut -d: -f1)
    if  grep -q "^$id|" "$csv_file"; then
        sed -i "${delete_line}d" "$csv_file"
        whiptail --msgbox "Dalete Complete!"  0 0
    else
        whiptail --msgbox "Error: Email '$email' not found!"  0 0
    fi
}

# function displayInSentEmail(){
#     local result="$(whiptail \
#                 --title "Sent Email" \
#                 --menu "Choose a topic" 20 60 3 \
#                 "1" "Select Sent Email" \
#                 "2" "Sent All Email" \
#                 "3" "Exit" \
#                 3>&1 1>&2 2>&3)"
#     echo $result
# }

function sentEmail(){

    sender_email="sender@dev.com"

    category=$(whiptail \
        --menu "Select category want sent email" 0 0 2 \
        "Personal" "" \
        "Work" "" \
        "Marketing" "" \
        "Newsletter" "" \
        3>&1 1>&2 2>&3)

    if [ $? -ne 0 ]; then
        whiptail --msgbox "Operation cancelled." 10 50
        return
    fi

    filtered_file=$(mktemp)
    grep -iE "^[^|]*\|[^|]*\|[^|]*\|[^|]*\|($category)\|" "$csv_file" > "$filtered_file"

    if [ -s "$filtered_file" ]; then
        echo "Found emails for category: $category"
    else
        echo "No emails found for category: $category"
        rm "$filtered_file"
    fi

    while IFS='|' read -r id email subject body category sent
    do
        if [[ "$sent" == "1" ]]; then
            continue
        fi

        json_data="{
        \"from\": {\"email\": \"$sender_email\"},
        \"to\": [{\"email\": \"$email\"}],
        \"subject\": \"$subject\",
        \"text\": \"$body\"
        }"

        curl --location --request POST \
        'https://sandbox.api.mailtrap.io/api/send/3996807' \
        --header 'Authorization: Bearer e20ecd28a5192b60e7dbc038de7552b9' \
        --header 'Content-Type: application/json' \
        --data-raw "$json_data" > /dev/null 2>&1
            
        sed -i "/^$id|/s/\([^|]*\)$/1/" "$csv_file"

    done < "$filtered_file"
    whiptail --msgbox "Successfully sent emails!" 10 50
    rm "$filtered_file"
}

function displayMenu(){
    local result=$(whiptail \
    --title "Email Scheduler" \
    --menu "Please select an option:" 20 60 6 \
    "1" "Add New Email" \
    "2" "View All Emails" \
    "3" "Edit Email" \
    "4" "Delete Email" \
    "5" "Sent Email" \
    "6" "Exit" \
    3>&1 1>&2 2>&3)
    echo $result
}

number=$(displayMenu)
while ((number != 6)); do
    case $number in
        "1")
            addNewEmail;;
        "2")
            viewAllEmails;;
        "3")
            editEmail;;
        "4")
            deleteEmail;;
        "5")
            sentEmail;;
    esac
    number=$(displayMenu)
done