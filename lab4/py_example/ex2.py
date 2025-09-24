import tkinter as tk
import time

class AppWithoutThreads:
    def __init__(self):
        self.root = tk.Tk()
        self.root.title("WITHOUT Threads - Will Freeze!")
        self.root.geometry("400x300")
        
        # Status label
        self.status_label = tk.Label(self.root, text="Ready", font=("Arial", 12))
        self.status_label.pack(pady=20)
        
        # Progress label
        self.progress_label = tk.Label(self.root, text="Progress: 0%", font=("Arial", 10))
        self.progress_label.pack(pady=10)
        
        # Buttons
        self.start_button = tk.Button(
            self.root, 
            text="Start Heavy Task", 
            command=self.heavy_task,
            font=("Arial", 12),
            bg="red",
            fg="white"
        )
        self.start_button.pack(pady=10)
        
        self.test_button = tk.Button(
            self.root, 
            text="Test Click (Try clicking during task!)", 
            command=self.test_click,
            font=("Arial", 10)
        )
        self.test_button.pack(pady=10)
        
        # Counter for test clicks
        self.click_count = 0
        self.click_label = tk.Label(self.root, text="Clicks: 0", font=("Arial", 10))
        self.click_label.pack(pady=10)
        
    def heavy_task(self):
        """Heavy task that blocks the GUI"""
        self.status_label.config(text="Working... GUI is FROZEN!")
        self.start_button.config(state="disabled")
        
        # This blocks the entire GUI for 5 seconds
        for i in range(6):
            time.sleep(1)  # Simulate work
            # Try to update progress - but GUI won't refresh!
            self.progress_label.config(text=f"Progress: {i*20}%")
            # self.root.update() # Even this won't help much
        
        self.status_label.config(text="Task Complete!")
        self.progress_label.config(text="Progress: 100%")
        self.start_button.config(state="normal")
    
    def test_click(self):
        """Test if GUI is responsive"""
        self.click_count += 1
        self.click_label.config(text=f"Clicks: {self.click_count}")
        print(f"Button clicked! Count: {self.click_count}")
    
    def run(self):
        self.root.mainloop()

if __name__ == "__main__":
    print("=== Tkinter WITHOUT Threads ===")
    print("Try clicking 'Test Click' button while heavy task is running!")
    print("You'll notice the GUI freezes and becomes unresponsive.")
    
    app = AppWithoutThreads()
    app.run()