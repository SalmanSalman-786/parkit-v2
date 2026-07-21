import { useEffect, useState } from "react";
import AdminLayout from "../layouts/AdminLayout";
import api from "../services/api";
import { Search, Car, Bike, ChevronLeft, ChevronRight, SearchX } from "lucide-react";

// Helper: deterministic floor level from bookingId string
const getFloorLevel = (bookingId) => {
  const num = bookingId ? parseInt(bookingId.replace(/\D/g, "")) || 42 : 12;
  return (num % 3) + 1;
};

// Helper: deterministic slot number from bookingId string
const getSlotNumber = (bookingId) =>
  bookingId ? (parseInt(bookingId.replace(/\D/g, "")) || 42) % 15 + 1 : "-";

const formatTime = (dateStr) => {
  if (!dateStr) return "\u2014";
  return new Date(dateStr).toLocaleString("en-IN", {
    day: "2-digit",
    month: "short",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
    hour12: true,
  });
};

const STATUS_CLASSES = {
  ACTIVE: "bg-green-500/10 text-green-400",
  COMPLETED: "bg-blue-500/10 text-blue-400",
  CANCELLED: "bg-red-500/10 text-red-400",
  BOOKED: "bg-yellow-500/10 text-yellow-400",
};

const ITEMS_PER_PAGE = 12;

export default function VehicleSearch() {
  const [bookings, setBookings] = useState([]);
  const [walkins, setWalkins] = useState([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState("");
  const [currentPage, setCurrentPage] = useState(1);

  useEffect(() => {
    const token = localStorage.getItem("token");
    const headers = { Authorization: `Bearer ${token}` };

    Promise.all([
      api.get("/admin/bookings", { headers }).catch(() => ({ data: [] })),
      api.get("/admin/walkins", { headers }).catch(() => ({ data: [] })),
    ]).then(([bookingsRes, walkinsRes]) => {
      setBookings(bookingsRes.data || []);
      setWalkins(walkinsRes.data || []);
      setLoading(false);
    });
  }, []);

  // Merge bookings and walk-ins into a unified vehicle list
  const allVehicles = [
    ...bookings.map((b) => ({
      key: b.id || b.bookingId,
      vehicleNumber: b.vehicleNumber || "\u2014",
      vehicleType: b.vehicleType || "\u2014",
      entryType: b.type === "WALKIN" ? "Walk-in" : "Booking",
      parkingLot: b.parkingName || "\u2014",
      floor: b.bookingId ? `L${getFloorLevel(b.bookingId)}` : "\u2014",
      slot: b.bookingId ? `S-${getSlotNumber(b.bookingId)}` : "\u2014",
      entryTime: b.startTime || b.entryTime || null,
      exitTime: b.endTime || b.exitTime || null,
      status: b.status || "\u2014",
      paymentMode: b.paymentMode || "N/A",
      amount: b.amount != null ? `\u20b9${b.amount}` : "\u2014",
    })),
    ...walkins.map((w) => ({
      key: `walkin-${w.vehicleNumber}`,
      vehicleNumber: w.vehicleNumber || "\u2014",
      vehicleType: w.vehicleType || "\u2014",
      entryType: "Walk-in",
      parkingLot: w.parkingName || "\u2014",
      floor: "\u2014",
      slot: "\u2014",
      entryTime: w.entryTime || null,
      exitTime: w.exitTime || null,
      status: w.status || "ACTIVE",
      paymentMode: w.paymentMode || "N/A",
      amount: w.amount != null ? `\u20b9${w.amount}` : "\u2014",
    })),
  ];

  // Deduplicate by vehicleNumber+entryTime+entryType to avoid double-listing walk-in bookings
  const seen = new Set();
  const deduplicated = allVehicles.filter((v) => {
    const dedupeKey = `${v.vehicleNumber}-${v.entryTime}-${v.entryType}`;
    if (seen.has(dedupeKey)) return false;
    seen.add(dedupeKey);
    return true;
  });

  // Real-time search filter (vehicle number only)
  const filtered = search.trim()
    ? deduplicated.filter((v) =>
        v.vehicleNumber.toLowerCase().includes(search.trim().toLowerCase())
      )
    : deduplicated;

  // Pagination
  const totalItems = filtered.length;
  const totalPages = Math.ceil(totalItems / ITEMS_PER_PAGE);
  const sliceStart = (currentPage - 1) * ITEMS_PER_PAGE;
  const pageItems = filtered.slice(sliceStart, sliceStart + ITEMS_PER_PAGE);

  // Reset page when search changes
  useEffect(() => {
    setCurrentPage(1);
  }, [search]);

  // KPI counts
  const totalVehicles = deduplicated.length;
  const activeCount = deduplicated.filter((v) => v.status === "ACTIVE").length;
  const completedCount = deduplicated.filter((v) => v.status === "COMPLETED").length;
  const walkinCount = deduplicated.filter((v) => v.entryType === "Walk-in").length;

  return (
    <AdminLayout>
      {/* Page Header */}
      <div className="mb-8 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl md:text-3xl font-extrabold text-white tracking-tight">
            Vehicle Search
          </h1>
          <p className="text-slate-400 text-sm mt-1">
            Search and inspect all vehicles &mdash; bookings and walk-ins in one place
          </p>
        </div>
      </div>

      {/* KPI Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        <div className="p-5 rounded-2xl bg-slate-900 border border-slate-800/80">
          <span className="text-[10px] text-slate-500 font-bold uppercase tracking-wider">
            Total Vehicles
          </span>
          <h3 className="text-3xl font-extrabold text-slate-100 mt-2">
            {loading ? "\u2014" : totalVehicles}
          </h3>
        </div>
        <div className="p-5 rounded-2xl bg-slate-900 border border-slate-800/80">
          <span className="text-[10px] text-slate-500 font-bold uppercase tracking-wider">
            Active
          </span>
          <h3 className="text-3xl font-extrabold text-green-400 mt-2">
            {loading ? "\u2014" : activeCount}
          </h3>
        </div>
        <div className="p-5 rounded-2xl bg-slate-900 border border-slate-800/80">
          <span className="text-[10px] text-slate-500 font-bold uppercase tracking-wider">
            Completed
          </span>
          <h3 className="text-3xl font-extrabold text-blue-400 mt-2">
            {loading ? "\u2014" : completedCount}
          </h3>
        </div>
        <div className="p-5 rounded-2xl bg-slate-900 border border-slate-800/80">
          <span className="text-[10px] text-slate-500 font-bold uppercase tracking-wider">
            Walk-ins
          </span>
          <h3 className="text-3xl font-extrabold text-purple-400 mt-2">
            {loading ? "\u2014" : walkinCount}
          </h3>
        </div>
      </div>

      {/* Search Bar */}
      <div className="p-5 rounded-2xl bg-slate-900 border border-slate-800/80 mb-6">
        <div className="flex items-center gap-2 text-slate-350 text-sm font-bold border-b border-slate-800/60 pb-3 mb-4">
          <Search size={16} className="text-blue-400" />
          <span>Search by Vehicle Number</span>
        </div>
        <div className="relative max-w-md">
          <input
            type="text"
            placeholder="Search vehicle number (e.g. KL01AB1234)..."
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="w-full pl-10 pr-10 py-2.5 bg-slate-950 border border-slate-800 focus:border-slate-600 focus:outline-none rounded-xl text-slate-200 text-sm placeholder-slate-600 transition-colors"
          />
          <Search
            className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-500 pointer-events-none"
            size={16}
          />
          {search && (
            <button
              onClick={() => setSearch("")}
              className="absolute right-3 top-1/2 -translate-y-1/2 text-slate-500 hover:text-slate-300 transition-colors text-base leading-none"
            >
              &times;
            </button>
          )}
        </div>
        {search && (
          <p className="text-xs text-slate-500 mt-2">
            {totalItems === 0
              ? "No results found"
              : `${totalItems} vehicle${totalItems !== 1 ? "s" : ""} matched`}
          </p>
        )}
      </div>

      {/* Table */}
      <div className="bg-slate-900 border border-slate-800/80 rounded-2xl overflow-hidden shadow-lg mb-6">
        {loading ? (
          <div className="flex items-center justify-center py-24">
            <div className="animate-spin rounded-full h-10 w-10 border-t-2 border-b-2 border-blue-500" />
          </div>
        ) : filtered.length === 0 ? (
          <div className="flex flex-col items-center justify-center py-24 gap-4">
            <div className="p-5 rounded-2xl bg-slate-800/60 border border-slate-700/50">
              <SearchX size={36} className="text-slate-500" />
            </div>
            <div className="text-center">
              <p className="text-slate-300 font-semibold text-base">
                No vehicles found
              </p>
              <p className="text-slate-500 text-sm mt-1">
                {search
                  ? `No results for "${search}". Try a different vehicle number.`
                  : "No vehicle data available yet."}
              </p>
            </div>
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs sm:text-sm">
              <thead className="sticky top-0 bg-slate-900 z-10 border-b border-slate-800 text-slate-400 font-bold uppercase tracking-wider">
                <tr>
                  <th className="p-4">Vehicle No.</th>
                  <th className="p-4">V. Type</th>
                  <th className="p-4">Type</th>
                  <th className="p-4">Parking Lot</th>
                  <th className="p-4">Floor / Slot</th>
                  <th className="p-4">Entry Time</th>
                  <th className="p-4">Exit Time</th>
                  <th className="p-4">Status</th>
                  <th className="p-4">Payment</th>
                  <th className="p-4">Amount</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60 text-slate-300">
                {pageItems.map((v) => (
                  <tr
                    key={v.key}
                    className="hover:bg-slate-800/30 transition-colors"
                  >
                    <td className="p-4">
                      <div className="flex items-center gap-2">
                        <span className="p-1.5 rounded-lg bg-slate-800 text-slate-400">
                          {v.vehicleType === "BIKE" ? (
                            <Bike size={12} />
                          ) : (
                            <Car size={12} />
                          )}
                        </span>
                        <span className="font-mono font-bold text-slate-100">
                          {v.vehicleNumber}
                        </span>
                      </div>
                    </td>
                    <td className="p-4 text-slate-400 uppercase text-[11px] font-semibold">
                      {v.vehicleType}
                    </td>
                    <td className="p-4">
                      <span
                        className={`px-2.5 py-0.5 rounded-md text-[10px] font-bold ${
                          v.entryType === "Walk-in"
                            ? "bg-purple-500/10 text-purple-400"
                            : "bg-cyan-500/10 text-cyan-400"
                        }`}
                      >
                        {v.entryType}
                      </span>
                    </td>
                    <td className="p-4 max-w-[140px] truncate text-slate-300">
                      {v.parkingLot}
                    </td>
                    <td className="p-4">
                      <span className="text-xs bg-slate-950 px-2.5 py-1 rounded-md text-slate-300 font-medium border border-slate-800">
                        {v.floor !== "\u2014" ? `${v.floor} / ${v.slot}` : "\u2014"}
                      </span>
                    </td>
                    <td className="p-4 text-slate-400 text-xs whitespace-nowrap">
                      {formatTime(v.entryTime)}
                    </td>
                    <td className="p-4 text-slate-400 text-xs whitespace-nowrap">
                      {formatTime(v.exitTime)}
                    </td>
                    <td className="p-4">
                      <span
                        className={`px-2.5 py-0.5 rounded-full text-[10px] font-bold uppercase tracking-wider ${
                          STATUS_CLASSES[v.status] ||
                          "bg-slate-800 text-slate-400"
                        }`}
                      >
                        {v.status}
                      </span>
                    </td>
                    <td className="p-4 uppercase text-slate-400 text-xs">
                      {v.paymentMode}
                    </td>
                    <td className="p-4 font-semibold text-slate-200">
                      {v.amount}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {/* Pagination */}
      {!loading && totalPages > 1 && (
        <div className="flex items-center justify-between px-6 py-4 bg-slate-900 border border-slate-800/80 rounded-2xl">
          <span className="text-xs text-slate-400">
            Showing{" "}
            <span className="font-bold text-slate-200">{sliceStart + 1}</span>{" "}
            to{" "}
            <span className="font-bold text-slate-200">
              {Math.min(sliceStart + ITEMS_PER_PAGE, totalItems)}
            </span>{" "}
            of{" "}
            <span className="font-bold text-slate-200">{totalItems}</span>{" "}
            vehicles
          </span>
          <div className="flex items-center gap-2">
            <button
              onClick={() => setCurrentPage((p) => Math.max(1, p - 1))}
              disabled={currentPage === 1}
              className={`p-2 rounded-lg border border-slate-800 transition-colors cursor-pointer ${
                currentPage === 1
                  ? "bg-slate-900/50 text-slate-600 cursor-not-allowed"
                  : "bg-slate-950 text-slate-300 hover:text-white hover:bg-slate-800"
              }`}
            >
              <ChevronLeft size={16} />
            </button>
            <div className="text-xs text-slate-400 px-3">
              Page{" "}
              <span className="font-bold text-slate-200">{currentPage}</span>{" "}
              of{" "}
              <span className="font-bold text-slate-200">{totalPages}</span>
            </div>
            <button
              onClick={() => setCurrentPage((p) => Math.min(totalPages, p + 1))}
              disabled={currentPage === totalPages}
              className={`p-2 rounded-lg border border-slate-800 transition-colors cursor-pointer ${
                currentPage === totalPages
                  ? "bg-slate-900/50 text-slate-600 cursor-not-allowed"
                  : "bg-slate-950 text-slate-300 hover:text-white hover:bg-slate-800"
              }`}
            >
              <ChevronRight size={16} />
            </button>
          </div>
        </div>
      )}
    </AdminLayout>
  );
}
