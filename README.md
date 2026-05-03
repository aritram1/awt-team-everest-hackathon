# 🚗 Electra Cars EV — Test Drive Booking Agent

This project showcases a conversational test drive booking solution built for **Electra Cars EV** using Salesforce. The goal is to replace long, static forms with a guided, step-by-step interaction that feels simple for the user and structured for the system.

## 🔹 What This Solution Does

The agent captures user inputs progressively instead of asking everything upfront. It collects:
- Phone number (mandatory starting point)
- Vehicle preference
- Preferred date and time
- Zip code for dealer identification

Once all details are captured and validated, the system creates a test drive booking and assigns it to the appropriate dealer.

## 🔹 Core Components Used

- **Lead / Contact** → Stores customer details  
- **Product2 & Vehicle Definition** → Manages vehicle options  
- **ServiceAppointment** → Represents the test drive booking  
- **WorkType (“Test Drive”)** → Defines duration and structure  
- **Service Territory / Zip Mapping** → Handles dealer assignment  

## 🔹 How It Works

1. User interacts with the agent  
2. Agent captures only missing inputs step by step  
3. Inputs are validated for completeness and format  
4. OTP verification ensures authenticity  
5. Dealer is identified using zip-based logic  
6. ServiceAppointment is created and assigned  
7. Booking confirmation is shared with the user  

## 🔹 Why This Design Works

- Reduces user effort by avoiding long forms  
- Ensures clean and complete data capture  
- Uses standard Salesforce objects for scalability  
- Automates dealer assignment and booking  
- Keeps the architecture simple and maintainable  