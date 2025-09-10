#!/bin/bash

#part function 
displayMenu(){
    echo ------------------------------
    echo "(1) Get book by ISBN or get all"
    echo "(2) Add new book"
    echo "(3) Add book to stock"
    echo "(4) Remove book from stock"
    echo "(5) Update book’s name by ISBN"
    echo "(6) Delete book by ISBN"
    echo "(7) Exit"
    echo ------------------------------
}

searchByISBN(){
    echo "Enter your ISBN to find:"
    read isbn
    echo ---------------------------------------------
    if grep -q "^$isbn|" file_2.txt; then
        grep "^$isbn|" file_2.txt
    else
        echo ISBN: $isbn not found!
    fi
}
getISBN(){
    number=0
    while ((number!=3)); do
        echo ---------------------------------------------
        echo Do you want to search by ISBN or all data?
        echo "(1) search by ISBN | (2) all data | (3) Exit"
        read number
        echo ---------------------------------------------
        case $number in
            1)
                searchByISBN;;
            2)
                cat file_2.txt;;
        esac
    done
}

addToStock(){
    number=0
     while ((number!=4)); do
        echo ---------------------------------------------
        echo Choose?
        echo "(1) Add Stock"
        echo "(2) search data by ISBN"
        echo "(3) View all data"
        echo "(4) Exit"
        read number

        case $number in
            1)  
                echo "Enter your ISBN to Update stock:"
                read isbn
                echo ---------------------------------------------
               if grep -q "^$isbn|" file_2.txt; then 
                    echo "Enter number stock:"
                    read number_stock
                    current_stock=$(grep "^$isbn|" file_2.txt | cut -d'|' -f3)
                    name=$(grep "^$isbn|" file_2.txt | cut -d'|' -f2)
                    new_stock=$((current_stock + number_stock))
                    sed -i "/^$isbn|/c\\$isbn|$name|$new_stock" file_2.txt
                    echo "Add stock complete!"
                else
                    echo ISBN: $isbn not found!
                fi
                ;;
            2)  
                searchByISBN;;
            3)
                echo ---------------------------------------------
                cat file_2.txt;;
        esac    
        echo ---------------------------------------------
    done
}

removeToStock(){
    number=0
     while ((number!=4)); do
        echo ---------------------------------------------
        echo Choose?
        echo "(1) remove Stock"
        echo "(2) search data by ISBN"
        echo "(3) View all data"
        echo "(4) Exit"
        read number

        case $number in
            1)  
                echo "Enter your ISBN to Update stock:"
                read isbn
                echo ---------------------------------------------
               if grep -q "^$isbn|" file_2.txt; then 
                    echo "Enter number stock:"
                    read number_stock
                    current_stock=$(grep "^$isbn|" file_2.txt | cut -d'|' -f3 | xargs)
                    if ((new_stock < current_stock)); then
                        new_stock=$((current_stock - number_stock))
                        name=$(grep "^$isbn|" file_2.txt | cut -d'|' -f2)
                        sed -i "/^$isbn|/c\\$isbn|$name|$new_stock" file_2.txt
                        echo "Add stock complete!"
                    else
                        echo "There is not enough product!"
                    fi
                else
                    echo ISBN: $isbn not found!
                fi
                ;;
            2)  
                searchByISBN;;
            3)
                echo ---------------------------------------------
                cat file_2.txt;;
        esac    
        echo ---------------------------------------------
    done
}

updateNameISBN(){
    number=0
    while ((number!=4)); do
        echo ---------------------------------------------
        echo Choose?
        echo "(1) update name by ISBN"
        echo "(2) search data by ISBN"
        echo "(3) View all data"
        echo "(4) Exit"
        read number

        case $number in
            1)  
                echo "Enter your ISBN to Update name:"
                read isbn
                echo ---------------------------------------------
               if grep "^$isbn|" file_2.txt; then 
                    echo "Enter new name:"
                    read new_name
                    sed -i "/^$isbn|/s/|[^|]*/|$new_name/" file_2.txt
                    echo "Update complete!"
                else
                    echo ISBN: $isbn not found!
                fi
                ;;
            2)  
                searchByISBN;;
            3)
                echo ---------------------------------------------
                cat file_2.txt;;
        esac    
        echo ---------------------------------------------
    done
}

deleteByISBN(){
    number=0
    while ((number!=4)); do
        echo ---------------------------------------------
        echo Choose?
        echo "(1) delate data by ISBN"
        echo "(2) search data by ISBN"
        echo "(3) View all data"
        echo "(4) Exit"
        read number

        case $number in
            1)  
                echo "Enter your ISBN to Delete data:"
                read isbn
                echo ---------------------------------------------
                start_line=$(grep -n "^$isbn|" file_2.txt | cut -d: -f1)
                if  grep -q "^$isbn|" file_2.txt; then
                    sed -i "${start_line}d" file_2.txt
                    echo "Dalete ISBN $isbn complete!"
                else
                    echo ISBN: $isbn not found!  
                fi
                ;;
            2)  
                searchByISBN;;
            3)
                echo ---------------------------------------------
                cat file_2.txt;;
        esac
        echo ---------------------------------------------
    done
}

createNewBook(){
    number=0
    while ((number != 2)); do
        echo -----[Add Book]------
        echo "Enter your ISBN:"
        read isbn

        echo "Enter your Title:"
        read title

        echo "Enter your Stock:"
        read stock

        echo "$isbn|$title|$stock" >> file_2.txt
        echo ---------------------
        echo Do you want to create?
        echo "(1) Yes | (2) No"
        read number
    done
}


#part main
displayMenu
read number

while ((number != 7)); do
    case $number in
        1)
            getISBN;;
        2)
            createNewBook;;
        3)
            addToStock;;
        4)
            removeToStock;;
        5)
            updateNameISBN;;
        6)
            deleteByISBN;;
        7)
            echo "Exit";;
    esac
    displayMenu
    read number
done