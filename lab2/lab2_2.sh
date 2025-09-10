#!/bin/bash

#part function 
displayMenu(){
    echo ------------------------------
    echo "(1) Get contact by Id or get all"
    echo "(2) Create contact"
    echo "(3) Update contact’s name by Id"
    echo "(4) Delete contact by Id"
    echo "(5) Exit"
    echo ------------------------------
}

searchByID(){
    echo "Enter your ID to find:"
    read id
    echo ---------------------------------------------
    if grep -q "^$id|" file_1.txt; then
        grep "^$id|" file_1.txt
    else
        echo ID: $id not found!
    fi
}

getContactByID(){
    number=0
    while ((number!=3)); do
        echo ---------------------------------------------
        echo Do you want to search by id or all data?
        echo "(1) search by id | (2) all data | (3) Exit"
        read number
        echo ---------------------------------------------
        case $number in
            1)
                searchByID;;
            2)
                cat file_1.txt;;
        esac
    done
}

createContact(){
    number=0
    while ((number != 2)); do
        echo -----[CrateContect]------
        echo "Enter your ID:"
        read id

        echo "Enter your name:"
        read name

        echo "Enter your birth date:"
        read birth

        echo "Enter your address:"
        read address

        echo "$id|$name|$birth|$address" >> file_1.txt
        echo ---------------------
        echo Do you want to create another contact?
        echo "(1) Yes | (2) No"
        read number
    done 
}

updateContactByID(){
    number=0
    while ((number!=4)); do
        echo ---------------------------------------------
        echo Choose?
        echo "(1) update name by id"
        echo "(2) search data by id"
        echo "(3) View all data"
        echo "(4) Exit"
        read number

        case $number in
            1)  
                echo "Enter your ID to Update name:"
                read id
                echo ---------------------------------------------
               if grep "^$id|" file_1.txt; then 
                    echo "Enter new name:"
                    read new_name
                    sed -i "/^$id|/s/|[^|]*/|$new_name/" file_1.txt
                    echo "Update complete!"
                else
                    echo ID: $id not found!
                fi
                ;;
            2)  
                searchByID;;
            3)
                echo ---------------------------------------------
                cat file_1.txt;;
        esac    
        echo ---------------------------------------------
    done
}
deleteContactByID(){
    number=0
    while ((number!=4)); do
        echo ---------------------------------------------
        echo Choose?
        echo "(1) delate data by id"
        echo "(2) search data by id"
        echo "(3) View all data"
        echo "(4) Exit"
        read number

        case $number in
            1)  
                echo "Enter your ID to Delete data:"
                read id
                echo ---------------------------------------------
                start_line=$(grep -n "^$id|" file_1.txt | cut -d: -f1)
                if  grep "^$id|" file_1.txt; then
                    sed -i "${start_line}d" file_1.txt
                    echo "Dalete ID $id complete!"
                else
                    echo ID: $id not found!  
                fi
                ;;
            2)  
                searchByID;;
            3)
                echo ---------------------------------------------
                cat file_1.txt;;
        esac
        echo ---------------------------------------------
    done

}

#part main
displayMenu
read number

while ((number != 5)); do
    case $number in
        1)
            getContactByID;;
        2)
            createContact;;
        3)
            updateContactByID;;
        4)
            deleteContactByID;;
        5)
        echo exit;;
    esac
    displayMenu
    read number
done