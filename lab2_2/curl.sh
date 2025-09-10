# echo 'Looking to send emails in production? Check out our Email API/SMTP product!'
# curl --location --request POST \
# 'https://sandbox.api.mailtrap.io/api/send/3996807' \
# --header 'Authorization: Bearer e20ecd28a5192b60e7dbc038de7552b9' \
# --header 'Content-Type: application/json' \
# --data-raw '{"from":{"email":"sender@example.com","name":"Mailtrap Test"},"to":[{"email":"receiver@example.com"}],"subject":"You are awesome!","text":"Congrats for sending test email with Mailtrap!","category":"Integration Test"}'



#!/bin/bash
# API_TOKEN="e20ecd28a5192b60e7dbc038de7552b9"
# SENDER_EMAIL="sender@dev.com"
# while IFS=, read -r recipient subject body category
# do
#     JSON_DATA="{
#     \"from\": {\"email\": \"$SENDER_EMAIL\"}, 
#     \"to\": [{\"email\": \"$recipient\"}], 
#     \"subject\": \"$subject\", 
#     \"text\": \"$body\"
#   }"
#   curl --location --request POST \
#   'https://sandbox.api.mailtrap.io/api/send/3996807' \
#     --header 'Authorization: Bearer e20ecd28a5192b60e7dbc038de7552b9' \
#     --header 'Content-Type: application/json' \
#     --data-raw "$JSON_DATA"
#   echo "Sent email to $recipient"
# done < fileEmail.csv

#!/bin/bash

# กำหนด API Token และ URL ของ Mailtrap
# ตามที่คุณให้มาในฟังก์ชัน sentAllEmail()
# Sandbox API Endpoint สำหรับบัญชีของคุณ
MAILTRAP_API_URL='https://sandbox.api.mailtrap.io/api/send/3996807'
# Authorization Bearer Token ของคุณ
MAILTRAP_API_TOKEN='e20ecd28a5192b60e7dbc038de7552b9'

# ที่อยู่อีเมลผู้ส่ง
# คุณสามารถกำหนดที่อยู่อีเมลใดก็ได้สำหรับการทดสอบใน Mailtrap Sandbox
SENDER_EMAIL="sender@dev.com" 

# ชื่อไฟล์ CSV ของคุณ
# แทนที่ fileEmail.csv ด้วยชื่อไฟล์ CSV จริงของคุณ
CSV_FILE="fileEmail.csv"

# ตรวจสอบว่าไฟล์ CSV มีอยู่จริงหรือไม่
if [ ! -f "$CSV_FILE" ]; then
  echo "Error: CSV file '$CSV_FILE' not found!"
  exit 1
fi

# นับจำนวนอีเมลทั้งหมดในไฟล์ CSV เพื่อใช้ในการคำนวณ Progress Bar
# grep -c . จะนับจำนวนบรรทัดที่ไม่ว่างเปล่า
TOTAL_EMAILS=$(grep -c . "$CSV_FILE")

# ตรวจสอบว่ามีอีเมลให้ส่งหรือไม่
if [ "$TOTAL_EMAILS" -eq 0 ]; then
    whiptail --msgbox "No emails found in $CSV_FILE. Nothing to send." 8 40
    echo "No emails to send."
    exit 0
fi

# เริ่มต้น Progress Bar ด้วย whiptail
{
    CURRENT_EMAIL_COUNT=0

    # อ่านไฟล์ CSV ทีละบรรทัด
    # IFS=, เป็นการบอกว่าให้ใช้เครื่องหมายจุลภาค (,) เป็นตัวคั่น
    # -r ป้องกันไม่ให้ backslash ถูกตีความเป็น escape sequence
    while IFS=, read -r recipient subject body category
    do
        CURRENT_EMAIL_COUNT=$((CURRENT_EMAIL_COUNT + 1))
        
        # คำนวณเปอร์เซ็นต์ความคืบหน้า
        PROGRESS=$((CURRENT_EMAIL_COUNT * 100 / TOTAL_EMAILS))

        # แสดงความคืบหน้าใน whiptail
        # XXX เป็นการบอก whiptail ว่าเริ่มข้อความใหม่สำหรับ bar
        # PROGRESS คือค่าเปอร์เซ็นต์
        # ข้อความที่แสดงใน bar
        echo "XXX"
        echo "$PROGRESS"
        echo "Sending email to $recipient ($CURRENT_EMAIL_COUNT/$TOTAL_EMAILS)..."
        echo "XXX"

        # สร้างข้อมูลอีเมลในรูปแบบ JSON สำหรับ Mailtrap API
        JSON_DATA="{
            \"from\": {\"email\": \"$SENDER_EMAIL\"}, 
            \"to\": [{\"email\": \"$recipient\"}], 
            \"subject\": \"$subject\", 
            \"text\": \"$body\"
        }"

        # ใช้ curl ส่งข้อมูลไปยัง Mailtrap API
        # --location ทำให้ curl ติดตาม redirect ได้
        # --request POST ระบุว่าเป็น HTTP POST request
        # --header 'Authorization: Bearer ...' สำหรับการยืนยันตัวตน
        # --header 'Content-Type: application/json' ระบุประเภทข้อมูลที่ส่ง
        # --data-raw ส่งข้อมูล JSON_DATA เป็น body ของ request
        curl --location --request POST \
        "$MAILTRAP_API_URL" \
        --header "Authorization: Bearer $MAILTRAP_API_TOKEN" \
        --header 'Content-Type: application/json' \
        --data-raw "$JSON_DATA"

        echo "Sent email to $recipient" # แสดงใน console ด้วย

        # อาจจะใส่ sleep ตรงนี้เล็กน้อยถ้าต้องการเห็นการอัปเดตของ Progress Bar ชัดเจนขึ้น
        # sleep 0.1 

    done < "$CSV_FILE"

    # เมื่อส่งครบทุกอีเมลแล้ว ให้ whiptail แสดง 100%
    echo "XXX"
    echo "100"
    echo "All emails sent successfully!"
    echo "XXX"

} | whiptail --gauge "Sending Emails" 6 60 0

echo "Done! All emails processed."
