import { useEffect, useState } from "react";
import AdminLayout from "../layouts/AdminLayout";
import api from "../services/api";
import { useSearchParams } from "react-router-dom";

export default function RevenueTransactions() {
  const [transactions, setTransactions] = useState([]);

  const [filter, setFilter] = useState("ALL");

  const [searchParams] = useSearchParams();

  const initialDate =
    searchParams.get("date") || new Date().toISOString().split("T")[0];

  const [selectedDate, setSelectedDate] = useState(initialDate);

  const [parkings, setParkings] = useState([]);

  const [selectedParking, setSelectedParking] = useState("");

  useEffect(() => {
    loadTransactions(initialDate, filter, selectedParking);
    loadParkings();
  }, []);

  const loadTransactions = async (date, selectedFilter, parkingId) => {
    try {
      const token = localStorage.getItem("accessToken");

      const res = await api.get(
        `/admin/revenue/transactions?date=${date}&filter=${selectedFilter}&parkingId=${parkingId}`,
        {
          headers: {
            Authorization: `Bearer ${token}`,
          },
        },
      );

      setTransactions(res.data);
    } catch (err) {
      console.error(err);
    }
  };

  const loadParkings = async () => {
    try {
      const token = localStorage.getItem("accessToken");

      const res = await api.get("/parking", {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      });

      setParkings(res.data);
    } catch (err) {
      console.error(err);
    }
  };

  const handleDateChange = (e) => {
    const date = e.target.value;

    setSelectedDate(date);

    loadTransactions(date, filter, selectedParking);
  };

  const handleFilter = (value) => {
    setFilter(value);

    loadTransactions(selectedDate, value, selectedParking);
  };

  const handleParkingChange = (e) => {
    const value = e.target.value;

    setSelectedParking(value);

    loadTransactions(selectedDate, filter, value);
  };

  const thStyle = {
    padding: "14px",
    textAlign: "left",
    color: "#334155",
    fontWeight: "600",
  };

  const tdStyle = {
    padding: "14px",
    color: "#0f172a",
  };

  const totalTransactions = transactions.length;
  const onlineTotal = transactions
    .filter((t) => t.paymentMode?.includes("ONLINE"))
    .reduce((sum, t) => sum + t.amount, 0);

  const cashTotal = transactions
    .filter((t) => t.paymentMode === "CASH")
    .reduce((sum, t) => sum + t.amount, 0);

  const netTotal = transactions.reduce((sum, t) => sum + t.amount, 0);

  const positiveTotal = transactions
    .filter((t) => t.amount > 0)
    .reduce((sum, t) => sum + t.amount, 0);

  const refundTotal = transactions
    .filter((t) => t.amount < 0)
    .reduce((sum, t) => sum + Math.abs(t.amount), 0);

  function StatCard({ title, value }) {
    return (
      <div
        style={{
          background: "#ffffff",
          border: "1px solid #e5e7eb",
          borderRadius: "20px",
          padding: "20px",
        }}
      >
        <div
          style={{
            color: "#6b7280",
            fontSize: "14px",
          }}
        >
          {title}
        </div>

        <div
          style={{
            fontSize: "32px",
            fontWeight: "700",
            color: "#111827",
            marginTop: "8px",
          }}
        >
          {value}
        </div>
      </div>
    );
  }

  const filterBtn = (value, label) => (
    <button
      onClick={() => handleFilter(value)}
      style={{
        background: filter === value ? "#15803d" : "#ffffff",
        color: filter === value ? "#ffffff" : "#374151",
        border: "1px solid #e5e7eb",
        borderRadius: "999px",
        padding: "10px 16px",
        cursor: "pointer",
        fontWeight: "600",
      }}
    >
      {label}
    </button>
  );

  return (
    <AdminLayout>
      <div
        style={{
          marginBottom: "25px",
        }}
      >
        <h1
          style={{
            margin: 0,
            color: "#111827",
            fontSize: "28px",
            fontWeight: "700",
          }}
        >
          Revenue Transactions
        </h1>

        <p
          style={{
            color: "#6b7280",
            marginTop: "5px",
          }}
        >
          View all revenue related transactions
        </p>
      </div>

      <div
        style={{
          display: "grid",
          gridTemplateColumns: "repeat(auto-fit,minmax(220px,1fr))",
          gap: "20px",
          marginBottom: "25px",
        }}
      >
        <StatCard title="Total Transactions" value={totalTransactions} />

        <StatCard title="Online Amount" value={`₹${onlineTotal}`} />

        <StatCard title="Cash Amount" value={`₹${cashTotal}`} />

        <StatCard title="Net Amount" value={`₹${netTotal}`} />
      </div>

      <div
        style={{
          background: "#ffffff",
          border: "1px solid #e5e7eb",
          borderRadius: "20px",
          padding: "20px",
          marginBottom: "25px",
        }}
      >
        <div
          style={{
            display: "grid",
            gridTemplateColumns: "repeat(auto-fit,minmax(250px,1fr))",
            gap: "20px",
            marginBottom: "20px",
          }}
        >
          <div>
            <label
              style={{
                display: "block",
                marginBottom: "8px",
                fontWeight: "600",
              }}
            >
              Date
            </label>

            <input
              type="date"
              value={selectedDate}
              onChange={handleDateChange}
              style={{
                width: "100%",
                padding: "12px",
                border: "1px solid #e5e7eb",
                borderRadius: "12px",
              }}
            />
          </div>

          <div>
            <label
              style={{
                display: "block",
                marginBottom: "8px",
                fontWeight: "600",
              }}
            >
              Parking
            </label>

            <select
              value={selectedParking}
              onChange={handleParkingChange}
              style={{
                width: "100%",
                padding: "12px",
                border: "1px solid #e5e7eb",
                borderRadius: "12px",
              }}
            >
              <option value="">All Parkings</option>

              {parkings.map((parking) => (
                <option key={parking.id} value={parking.id}>
                  {parking.name}
                </option>
              ))}
            </select>
          </div>
        </div>

        <div
          style={{
            display: "flex",
            flexWrap: "wrap",
            gap: "10px",
          }}
        >
          {filterBtn("ALL", "All")}
          {filterBtn("ONLINE", "Online")}
          {filterBtn("CASH", "Cash")}
        </div>
      </div>

      <hr
        style={{
          border: "none",
          borderTop: "1px solid #e5e7eb",
          marginBottom: "25px",
        }}
      />

      {transactions.length === 0 ? (
        <div
          style={{
            background: "#ffffff",
            border: "1px solid #e5e7eb",
            borderRadius: "20px",
            padding: "24px",
            color: "#6b7280",
          }}
        >
          No transactions found.
        </div>
      ) : (
        <div
          style={{
            background: "#ffffff",
            borderRadius: "20px",
            border: "1px solid #e5e7eb",
            overflow: "hidden",
          }}
        >
          <table
            style={{
              width: "100%",
              borderCollapse: "collapse",
            }}
          >
            <thead>
              <tr
                style={{
                  background: "#f8fafc",
                }}
              >
                <th style={thStyle}>Type</th>
                <th style={thStyle}>Parking</th>
                <th style={thStyle}>Booking</th>
                <th style={thStyle}>Vehicle</th>
                <th style={thStyle}>Payment</th>
                <th style={thStyle}>Amount</th>
                <th style={thStyle}>Time</th>
              </tr>
            </thead>

            <tbody>
              {transactions.map((tx, index) => (
                <tr
                  key={index}
                  style={{
                    borderTop: "1px solid #e5e7eb",
                  }}
                >
                  <td style={tdStyle}>
                    <span
                      style={{
                        padding: "5px 10px",
                        borderRadius: "20px",
                        fontSize: "12px",
                        fontWeight: "600",
                        background: tx.transactionType?.includes("REFUND")
                          ? "#fee2e2"
                          : tx.transactionType === "FINE"
                            ? "#fef3c7"
                            : "#dcfce7",
                        color: tx.transactionType?.includes("REFUND")
                          ? "#991b1b"
                          : tx.transactionType === "FINE"
                            ? "#92400e"
                            : "#166534",
                      }}
                    >
                      {tx.transactionType
                        .replaceAll("_", " ")
                        .replace(/\b\w/g, (c) => c.toUpperCase())}
                    </span>
                  </td>

                  <td style={tdStyle}>{tx.parkingName || "-"}</td>

                  <td style={tdStyle}>{tx.bookingId || "-"}</td>

                  <td style={tdStyle}>{tx.vehicleNumber || "-"}</td>

                  <td style={tdStyle}>
                    <span
                      style={{
                        padding: "5px 10px",
                        borderRadius: "20px",
                        background: tx.paymentMode?.includes("ONLINE")
                          ? "#dbeafe"
                          : "#dcfce7",
                        color: tx.paymentMode?.includes("ONLINE")
                          ? "#1d4ed8"
                          : "#166534",
                        fontSize: "12px",
                        fontWeight: "600",
                      }}
                    >
                      {tx.paymentMode || "-"}
                    </span>
                  </td>

                  <td
                    style={{
                      ...tdStyle,
                      fontWeight: "700",
                      color: tx.amount >= 0 ? "#15803d" : "#dc2626",
                    }}
                  >
                    {tx.amount >= 0
                      ? `+₹${tx.amount}`
                      : `-₹${Math.abs(tx.amount)}`}
                  </td>

                  <td style={tdStyle}>
                    {tx.dateTime
                      ? new Date(tx.dateTime).toLocaleString("en-IN", {
                          day: "2-digit",
                          month: "short",
                          year: "numeric",
                          hour: "2-digit",
                          minute: "2-digit",
                        })
                      : "-"}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
          <div
            style={{
              display: "grid",
              gridTemplateColumns: "repeat(auto-fit,minmax(220px,1fr))",
              gap: "20px",
              padding: "24px",
              borderTop: "1px solid #e5e7eb",
              background: "#f8fafc",
            }}
          >
            <StatCard title="Online Total" value={`₹${onlineTotal}`} />

            <StatCard title="Cash Total" value={`₹${cashTotal}`} />

            <StatCard title="Collections" value={`₹${positiveTotal}`} />

            <StatCard title="Refunds" value={`₹${refundTotal}`} />

            <StatCard title="Net Total" value={`₹${netTotal}`} />
          </div>
        </div>
      )}
    </AdminLayout>
  );
}
