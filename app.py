import tkinter as tk
from tkinter import ttk, messagebox, simpledialog
import mysql.connector
from ttkthemes import ThemedTk
from datetime import datetime
from tkinter import *
from tkcalendar import DateEntry
import datetime

class HealthcareApp:
    """
    Main application class for the Natembea Healthcenter Management System.
    """

    def __init__(self, master):
        """
        Initialize the HealthcareApp.

        Args:
            master (Tk): The root window of the application.
        """
        self.master = master
        self.master.title("Natembea Healthcenter Management System")
        self.master.geometry("800x600")

        # Connect to the database
        self.db_connection = self.connect_to_database()
        
        # Create the main notebook for tabs
        self.notebook = ttk.Notebook(self.master)
        self.notebook.pack(fill=tk.BOTH, expand=True)

        # Create tabs for different functionalities
        self.create_appointments_tab()
        self.create_medication_inventory_tab()
        self.create_supplier_inventory_tab()
        self.create_emergency_visits_tab()
        self.create_medication_usage_tab()
        self.create_specialist_schedules_tab()
        self.create_patient_admissions_tab()
        self.create_emergency_staff_tab()

    def connect_to_database(self):
        """
        Establish a connection to the MySQL database.

        Returns:
            mysql.connector.connection.MySQLConnection: Database connection object.
        """
        try:
            connection = mysql.connector.connect(
                host="localhost",
                user="root",
                password="she-isreal156",
                port=3307,
                database="Natembea"
            )
            return connection
        except mysql.connector.Error as err:
            messagebox.showerror("Database Connection Error", f"Error: {err}")
            return None

    def execute_query(self, query, params=None):
        """
        Execute a SQL query on the database.

        Args:
            query (str): SQL query to execute.
            params (tuple, optional): Parameters for the query.

        Returns:
            list: Result of the query for SELECT statements.
            mysql.connector.cursor.MySQLCursor: Cursor for INSERT and DELETE operations.
        """
        cursor = self.db_connection.cursor()
        try:
            if params:
                cursor.execute(query, params)
            else:
                cursor.execute(query)
            if query.strip().upper().startswith("SELECT"):
                result = cursor.fetchall()
                return result
            else:
                return cursor  # Return the cursor for INSERT and DELETE operations
        except mysql.connector.Error as err:
            messagebox.showerror("Query Execution Error", f"Error: {err}")
            return None
        finally:
            if query.strip().upper().startswith("SELECT"):
                cursor.close()

    def create_appointments_tab(self):
        """
        Create and populate the Appointments tab.
        """
        tab = ttk.Frame(self.notebook)
        self.notebook.add(tab, text="Appointments")

        # Create search frame
        search_frame = ttk.Frame(tab)
        search_frame.pack(pady=10)

        # Add search label and entry
        search_label = ttk.Label(search_frame, text="Search Appointments:")
        search_label.pack(side=tk.LEFT)

        search_entry = ttk.Entry(search_frame)
        search_entry.pack(side=tk.LEFT)

        # Add search button
        search_button = ttk.Button(search_frame, text="Search", command=lambda: self.load_appointments(tree, search_entry.get()))
        search_button.pack(side=tk.LEFT)

        # Create treeview for appointments
        columns = ("AppointmentID", "PatientName", "SpecialistName", "Date", "Reason")
        tree = ttk.Treeview(tab, columns=columns, show="headings")

        for col in columns:
            tree.heading(col, text=col)
            tree.column(col, width=100)

        tree.pack(fill=tk.BOTH, expand=True)

        # Add refresh button
        refresh_button = ttk.Button(tab, text="Refresh", command=lambda: self.load_appointments(tree))
        refresh_button.pack()

        # Add and remove appointment buttons
        add_button = ttk.Button(tab, text="Add Appointment", command=self.add_appointment)
        add_button.pack(side=tk.LEFT, padx=5)

        remove_button = ttk.Button(tab, text="Remove Appointment", command=lambda: self.remove_appointment(tree))
        remove_button.pack(side=tk.LEFT, padx=5)

        # Load initial appointments
        self.load_appointments(tree)

    def load_appointments(self, tree, search_term=''):
        """
        Load appointments into the treeview.

        Args:
            tree (ttk.Treeview): The treeview to populate with appointments.
            search_term (str, optional): Term to filter appointments.
        """
        query = """
        SELECT 
        a.AppointmentID, 
        CONCAT(p.FName, ' ', p.LName) AS PatientName, 
        CONCAT(s.Fname, ' ', s.Lname) AS SpecialistName, 
        a.AppointmentDate, 
        a.Reason
        FROM 
        Appointment a
        INNER JOIN 
        Person p ON a.PersonID = p.PersonID
        INNER JOIN 
        Specialists s ON a.SpecialistID = s.SpecialistID
        WHERE
        CONCAT(p.FName, ' ', p.LName) LIKE %s OR 
        CONCAT(s.Fname, ' ', s.Lname) LIKE %s OR 
        a.Reason LIKE %s
        ORDER BY 
        a.AppointmentDate
        """
        appointments = self.execute_query(query, (f"%{search_term}%", f"%{search_term}%", f"%{search_term}%"))
        
        for item in tree.get_children():
            tree.delete(item)
        
        for appointment in appointments:
            tree.insert("", "end", values=appointment)

    def add_appointment(self):
        """
        Open a dialog to add a new appointment.
        """
        dialog = tk.Toplevel(self.master)
        dialog.title("Add Appointment")
        dialog.geometry("300x250")

        patients = self.execute_query("SELECT PersonID, CONCAT(FName, ' ', LName) FROM Person")
        specialists = self.execute_query("SELECT SpecialistID, CONCAT(Fname, ' ', Lname) FROM Specialists")

        ttk.Label(dialog, text="Select Patient:").pack(pady=5)
        patient_var = tk.StringVar()
        patient_dropdown = ttk.Combobox(dialog, textvariable=patient_var)
        patient_dropdown['values'] = [f"{name} (ID: {id})" for id, name in patients]
        patient_dropdown.pack(pady=5)

        ttk.Label(dialog, text="Select Specialist:").pack(pady=5)
        specialist_var = tk.StringVar()
        specialist_dropdown = ttk.Combobox(dialog, textvariable=specialist_var)
        specialist_dropdown['values'] = [f"{name} (ID: {id})" for id, name in specialists]
        specialist_dropdown.pack(pady=5)

        ttk.Label(dialog, text="Select Date:").pack(pady=5)
        date_entry = DateEntry(dialog, width=12, background='darkblue', foreground='white', borderwidth=2)
        date_entry.pack(pady=5)

        ttk.Label(dialog, text="Enter Time (HH:MM):").pack(pady=5)
        time_entry = ttk.Entry(dialog)
        time_entry.pack(pady=5)

        ttk.Label(dialog, text="Enter Reason:").pack(pady=5)
        reason_entry = ttk.Entry(dialog)
        reason_entry.pack(pady=5)

        def submit():
            """
            Submit the new appointment to the database.
            """
            patient_id = patient_var.get().split("ID: ")[1][:-1]
            specialist_id = specialist_var.get().split("ID: ")[1][:-1]
            date = date_entry.get_date().strftime("%Y-%m-%d")
            time = time_entry.get()
            reason = reason_entry.get()

            datetime_str = f"{date} {time}:00"

            query = """
            INSERT INTO Appointment (PersonID, SpecialistID, AppointmentDate, Reason)
            VALUES (%s, %s, %s, %s)
            """
            self.execute_query(query, (patient_id, specialist_id, datetime_str, reason))
            self.db_connection.commit()  # Commit the changes to the database
            messagebox.showinfo("Success", "Appointment added successfully!")
            dialog.destroy()
            self.load_appointments(self.notebook.children['!frame'].children['!treeview'])

        ttk.Button(dialog, text="Submit", command=submit).pack(pady=10)

    def remove_appointment(self, tree):
        """
        Remove the selected appointment from the database.

        Args:
            tree (ttk.Treeview): The treeview containing the appointments.
        """
        selected_item = tree.selection()
        if not selected_item:
            messagebox.showwarning("Warning", "No appointment selected")
            return

        appointment_id = tree.item(selected_item[0], 'values')[0]
        confirm = messagebox.askyesno("Confirm Delete", "Are you sure you want to delete this appointment?")
        if confirm:
           query = "DELETE FROM Appointment WHERE AppointmentID = %s"
           self.execute_query(query, (appointment_id,))
           self.db_connection.commit()  # Commit the changes to the database
           messagebox.showinfo("Success", "Appointment removed successfully!")
           self.load_appointments(tree)

    def create_medication_inventory_tab(self):
        """
        Create and populate the Medication Inventory tab.
        """
        tab = ttk.Frame(self.notebook)
        self.notebook.add(tab, text="Medication Inventory")

        columns = ("MedName", "Dosage", "QtyAvailable")
        tree = ttk.Treeview(tab, columns=columns, show="headings")

        for col in columns:
            tree.heading(col, text=col)
            tree.column(col, width=100)

        tree.pack(fill=tk.BOTH, expand=True)

        refresh_button = ttk.Button(tab, text="Refresh", command=lambda: self.load_medication_inventory(tree))
        refresh_button.pack()

        self.load_medication_inventory(tree)

    def load_medication_inventory(self, tree):
        """
        Load medication inventory into the treeview.

        Args:
            tree (ttk.Treeview): The treeview to populate with medication inventory.
        """
        query = """
        SELECT 
            m.MedName, 
            m.Dosage, 
            i.QtyAvailable
        FROM 
            Medication m
        INNER JOIN 
            Inventory i ON m.MedicationID = i.MedicationID
        ORDER BY 
            m.MedName
        """
        inventory = self.execute_query(query)
        
        for item in tree.get_children():
            tree.delete(item)
        
        for med in inventory:
            tree.insert("", "end", values=med)

    def create_supplier_inventory_tab(self):
        """
        Create and populate the Supplier Inventory tab.
        """
        tab = ttk.Frame(self.notebook)
        self.notebook.add(tab, text="Supplier Inventory")

        columns = ("Supplier", "TotalQuantity")
        tree = ttk.Treeview(tab, columns=columns, show="headings")

        for col in columns:
            tree.heading(col, text=col)
            tree.column(col, width=100)

        tree.pack(fill=tk.BOTH, expand=True)

        refresh_button = ttk.Button(tab, text="Refresh", command=lambda: self.load_supplier_inventory(tree))
        refresh_button.pack()

        self.load_supplier_inventory(tree)

    def load_supplier_inventory(self, tree):
        """
        Load supplier inventory into the treeview.

        Args:
            tree (ttk.Treeview): The treeview to populate with supplier inventory.
        """
        query = """
        SELECT 
            Inventory.supplier,
            SUM(Inventory.QtyAvailable) AS TotalQuantity
        FROM
            Inventory
        GROUP BY
            Inventory.supplier
        ORDER BY
            TotalQuantity DESC
        """
        inventory = self.execute_query(query)
        
        for item in tree.get_children():
            tree.delete(item)
        
        for supplier in inventory:
            tree.insert("", "end", values=supplier)

    def create_emergency_visits_tab(self):
        """
        Create and populate the Emergency Visits tab.
        """
        tab = ttk.Frame(self.notebook)
        self.notebook.add(tab, text="Emergency Visits")

        columns = ("EmergencyID", "PatientName", "EmergencyDate", "EmergencyType")
        tree = ttk.Treeview(tab, columns=columns, show="headings")

        for col in columns:
            tree.heading(col, text=col)
            tree.column(col, width=100)

        tree.pack(fill=tk.BOTH, expand=True)

        refresh_button = ttk.Button(tab, text="Refresh", command=lambda: self.load_emergency_visits(tree))
        refresh_button.pack()

        self.load_emergency_visits(tree)

    def load_emergency_visits(self, tree):
        """
        Load emergency visits into the treeview.

        Args:
            tree (ttk.Treeview): The treeview to populate with emergency visits.
        """
        query = """
        SELECT 
            e.EmergencyID, 
            CONCAT(p.FName, ' ', p.LName) AS PatientName, 
            e.EmergencyDate, 
            e.EmergencyType
        FROM 
            Emergency e
        INNER JOIN 
            Person p ON e.PersonID = p.PersonID
        ORDER BY 
            e.EmergencyDate DESC
        """
        visits = self.execute_query(query)
        
        for item in tree.get_children():
            tree.delete(item)
        
        for visit in visits:
            tree.insert("", "end", values=visit)

    def create_medication_usage_tab(self):
        """
        Create and populate the Medication Usage tab.
        """
        tab = ttk.Frame(self.notebook)
        self.notebook.add(tab, text="Medication Usage")

        columns = ("MedName", "PatientName", "UsageDate", "Dosage")
        tree = ttk.Treeview(tab, columns=columns, show="headings")

        for col in columns:
            tree.heading(col, text=col)
            tree.column(col, width=100)

        tree.pack(fill=tk.BOTH, expand=True)

        refresh_button = ttk.Button(tab, text="Refresh", command=lambda: self.load_medication_usage(tree))
        refresh_button.pack()

        self.load_medication_usage(tree)

    
    def load_medication_usage(self, tree):
        """
        Load medication usage data into the treeview.

        Args:
        tree (ttk.Treeview): The treeview to populate with medication usage data.
        """
        query = """
        SELECT 
        m.MedName, 
        CONCAT(p.FName, ' ', p.LName) AS PatientName, 
        r.VisitDate
        FROM 
        MedicalMedications mm
        INNER JOIN 
        Medication m ON mm.MedicationID = m.MedicationID
        INNER JOIN 
        MedicalRecord r ON mm.MedicalRecordID = r.RecordID
        INNER JOIN 
        Person p ON r.RecordPatientID = p.PersonID
        WHERE 
        m.MedName LIKE '%Paracetamol%'
        ORDER BY 
        r.VisitDate DESC
        """
        usage = self.execute_query(query)

        # Clear existing items in the treeview
        for item in tree.get_children():
            tree.delete(item)

        # Insert fetched medication usage data into the treeview
        for record in usage:
            tree.insert("", "end", values=record)


    def create_specialist_schedules_tab(self):
        """
        Create and populate the Specialist Schedules tab.
        """
        tab = ttk.Frame(self.notebook)
        self.notebook.add(tab, text="Specialist Schedules")

        # Create treeview for specialist schedules
        columns = ("SpecialistName", "DayOfWeek", "StartTime", "EndTime")
        tree = ttk.Treeview(tab, columns=columns, show="headings")

        for col in columns:
            tree.heading(col, text=col)
            tree.column(col, width=100)

        tree.pack(fill=tk.BOTH, expand=True)

        # Add refresh button
        refresh_button = ttk.Button(tab, text="Refresh", command=lambda: self.load_specialist_schedules(tree))
        refresh_button.pack()

        # Load initial specialist schedules
        self.load_specialist_schedules(tree)

    def load_specialist_schedules(self, tree):
        """
        Load specialist schedules data into the treeview.

        Args:
        tree (ttk.Treeview): The treeview to populate with specialist schedules data.
        """
        query = """
        SELECT 
        CONCAT(s.Fname, ' ', s.Lname) AS SpecialistName, 
        COUNT(a.AppointmentID) AS NumberOfAppointments
        FROM 
        Specialists s
        LEFT JOIN 
        Appointment a ON s.SpecialistID = a.SpecialistID
        GROUP BY 
        s.SpecialistID
        ORDER BY 
        NumberOfAppointments DESC;
        """
        schedules = self.execute_query(query)

        # Clear existing items in the treeview
        for item in tree.get_children():
            tree.delete(item)

        # Insert fetched specialist schedules data into the treeview
        for schedule in schedules:
            tree.insert("", "end", values=schedule)


    def create_patient_admissions_tab(self):
        """
        Create and populate the Patient Admissions tab.
        """
        tab = ttk.Frame(self.notebook)
        self.notebook.add(tab, text="Patient Admissions")

        # Create treeview for patient admissions
        columns = ("AdmissionID", "PatientName", "AdmissionDate", "Reason")
        tree = ttk.Treeview(tab, columns=columns, show="headings")

        for col in columns:
            tree.heading(col, text=col)
            tree.column(col, width=100)

        tree.pack(fill=tk.BOTH, expand=True)

        # Add refresh button
        refresh_button = ttk.Button(tab, text="Refresh", command=lambda: self.load_patient_admissions(tree))
        refresh_button.pack()

        # Load initial patient admissions
        self.load_patient_admissions(tree)

    def load_patient_admissions(self, tree):
        """
        Load patient admissions data into the treeview.

        Args:
        tree (ttk.Treeview): The treeview to populate with patient admissions data.
        """
        query = """
        SELECT  
        CONCAT(p.FName, ' ', p.LName) AS PatientName, 
        a.AdmissionDate, 
        a.DischargeDate
        FROM 
        Admission a
        INNER JOIN 
        Appointment ap ON a.AppointmentID = ap.AppointmentID
        INNER JOIN 
        Person p ON ap.PersonID = p.PersonID
        WHERE 
        a.DischargeDate IS NOT NULL
        ORDER BY 
        a.AdmissionDate DESC
        """
        admissions = self.execute_query(query)
    
        # Clear existing items in the treeview
        for item in tree.get_children():
            tree.delete(item)
    
        # Insert fetched patient admissions data into the treeview
        for admission in admissions:
            tree.insert("", "end", values=admission)

    def create_emergency_staff_tab(self):
        """
        Create and populate the Emergency Staff tab.
        """
        tab = ttk.Frame(self.notebook)
        self.notebook.add(tab, text="Emergency Staff")

        # Create treeview for emergency staff
        column = ("Name")
        tree = ttk.Treeview(tab, column=column, show="headings")
        tree.heading(column, text=column)
        tree.column(column, width=100)

        tree.pack(fill=tk.BOTH, expand=True)

        # Add refresh button
        refresh_button = ttk.Button(tab, text="Refresh", command=lambda: self.load_emergency_staff(tree))
        refresh_button.pack()

        # Load initial emergency staff data
        self.load_emergency_staff(tree)

    def load_emergency_staff(self, tree):
        """
        Load emergency staff data into the treeview.

        Args:
        tree (ttk.Treeview): The treeview to populate with emergency staff data.
        """
        query = """
        SELECT  
        CONCAT(s.FName, ' ', s.LName) AS Name
        FROM 
        NatembeaStaff s
        JOIN
        Emergency e ON s.NatembeaStaffID = e.NatembeaStaffID
        ORDER BY 
        Name
        """
        staff = self.execute_query(query)

        # Clear existing items in the treeview
        for item in tree.get_children():
            tree.delete(item)

        # Insert fetched emergency staff data into the treeview
        for member in staff:
            tree.insert("", "end", values=member)


if __name__ == "__main__":
    # Create the main application window
    root = ThemedTk(theme="radiance")
    # Initialize the HealthcareApp
    app = HealthcareApp(root)
    # Start the main event loop
    root.mainloop()