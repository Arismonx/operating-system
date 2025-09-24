import tkinter as tk
import threading
import time
import queue

class AppWithThreads:
    def __init__(self):
        self.root = tk.Tk()
        self.root.title("WITH Threads - Stays Responsive!")
        self.root.geometry("400x300")
        
        # Queue for thread communication
        self.queue = queue.Queue()
        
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
            command=self.start_heavy_task,
            font=("Arial", 12),
            bg="green",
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
        
        # Start checking queue
        self.check_queue()
        
    def start_heavy_task(self):
        """Start heavy task in a separate thread"""
        self.status_label.config(text="Working... GUI stays responsive!")
        self.start_button.config(state="disabled")
        
        # Start the heavy task in a background thread
        task_thread = threading.Thread(target=self.heavy_task_thread)
        task_thread.daemon = True  # Dies when main program exits
        task_thread.start()
    
    def heavy_task_thread(self):
        """Heavy task running in background thread"""
        try:
            for i in range(6):
                time.sleep(1)  # Simulate work
                
                # Send progress update to main thread via queue
                progress = i * 20
                self.queue.put(("progress", progress))
            
            # Task completed
            self.queue.put(("complete", None))
            
        except Exception as e:
            self.queue.put(("error", str(e)))
    
    def check_queue(self):
        """Check for messages from background thread"""
        try:
            while True:
                message_type, data = self.queue.get_nowait()
                
                if message_type == "progress":
                    self.progress_label.config(text=f"Progress: {data}%")
                
                elif message_type == "complete":
                    self.status_label.config(text="Task Complete!")
                    self.progress_label.config(text="Progress: 100%")
                    self.start_button.config(state="normal")
                
                elif message_type == "error":
                    self.status_label.config(text=f"Error: {data}")
                    self.start_button.config(state="normal")
                
        except queue.Empty:
            pass  # No messages in queue
        
        # Check again in 100ms
        self.root.after(100, self.check_queue)
    
    def test_click(self):
        """Test if GUI is responsive"""
        self.click_count += 1
        self.click_label.config(text=f"Clicks: {self.click_count}")
        print(f"Button clicked! Count: {self.click_count}")
    
    def run(self):
        self.root.mainloop()

if __name__ == "__main__":
    print("=== Tkinter WITH Threads ===")
    print("Try clicking 'Test Click' button while heavy task is running!")
    print("You'll notice the GUI stays responsive and updates smoothly.")
    
    app = AppWithThreads()
    app.run()