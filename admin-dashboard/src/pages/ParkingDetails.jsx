import { useEffect, useState } from "react";
import { useParams, useNavigate } from "react-router-dom";
import AdminLayout from "../layouts/AdminLayout";
import Modal from "../components/ui/Modal";
import api from "../services/api";
import {
  MapPin,
  ArrowLeft,
  Trash2,
  Edit3,
  User,
  CreditCard,
  Clock,
  Search,
} from "lucide-react";
import Drawer from "../components/ui/Drawer";

export default function ParkingDetails() {
  const { id } = useParams();
  const navigate = useNavigate();

  const [parking, setParking] = useState(null);
  const [bookings, setBookings] = useState([]);
  const [activeTab, setActiveTab] = useState("cars"); // "cars" or "bikes"
  const [vehicleSearch, setVehicleSearch] = useState("");
  const [deleteModalOpen, setDeleteModalOpen] = useState(false);

  // Drawer state for slot detail view
  const [selectedSlot, setSelectedSlot] = useState(null);
  const [isDrawerOpen, setIsDrawerOpen] = useState(false);

  useEffect(() => {
    loadParking();
    loadBookings();
  }, [id]);

  const loadParking = async () => {
    try {
      const res = await api.get(`/parking/${id}`);
      setParking(res.data);
    } catch (err) {
      console.error(err);
    }
  };

  const loadBookings = async () => {
    try {
      const res = await api.get("/admin/bookings");
      setBookings(res.data);
    } catch (err) {
      console.error(err);
    }
  };

  const deleteParking = async () => {
    try {
      await api.delete(`/parking/${id}`);

      setDeleteModalOpen(false);

      alert("Parking deleted successfully");

      navigate("/parkings");
    } catch (err) {
      console.error(err);

      const message =
        err.response?.data?.message ||
        err.response?.data ||
        "Failed to delete parking";

      alert(message);
    }
  };

  if (!parking) {
    return (
      <AdminLayout>
        <div className="flex flex-col items-center justify-center h-[60vh]">
          <div className="animate-spin rounded-full h-10 w-10 border-t-2 border-b-2 border-cyan-500"></div>

          <p className="mt-4 text-slate-400 text-sm">
            Loading parking details...
          </p>
        </div>
      </AdminLayout>
    );
  }

  // Helper to get floor level deterministically from bookingId
  const getFloorLevel = (bookingId) => {
    const num = bookingId ? parseInt(bookingId.replace(/\D/g, "")) || 42 : 12;
    return (num % 3) + 1; // 1, 2, or 3
  };

  // Filter bookings that belong to this parking lot (all statuses)
  const lotBookings = bookings.filter((b) => b.parkingId === id);
  const filteredLotBookings = lotBookings.filter((b) =>
    (b.vehicleNumber || "").toLowerCase().includes(vehicleSearch.toLowerCase()),
  );
  // Helper for active bookings used in slot grid
  const activeLotBookings = bookings.filter(
    (b) => b.parkingId === id && b.status === "ACTIVE",
  );
  const activeCars = activeLotBookings.filter((b) => b.vehicleType === "CAR");
  const activeBikes = activeLotBookings.filter((b) => b.vehicleType === "BIKE");

  // Grid Builder helpers
  const generateSlots = (type) => {
    const capacity =
      type === "cars"
        ? parking.fourWheelerCapacity
        : parking.twoWheelerCapacity;
    const activeList = type === "cars" ? activeCars : activeBikes;

    return Array.from({ length: capacity }).map((_, index) => {
      const slotLabel = `Slot ${index + 1}`;

      // Determine if occupied, reserved, or available
      // 1. Occupied: map to active bookings sequentially
      if (index < activeList.length) {
        return {
          id: index,
          label: slotLabel,
          status: "OCCUPIED",
          vehicle: activeList[index],
        };
      }

      // 2. Reserved: simulate a few reserved slots (e.g. index 7 & 12, or about 8% of capacity)
      const isReserved = (index + 3) % 9 === 0;
      if (isReserved) {
        return {
          id: index,
          label: slotLabel,
          status: "RESERVED",
          vehicle: null,
        };
      }

      // 3. Available
      return {
        id: index,
        label: slotLabel,
        status: "AVAILABLE",
        vehicle: null,
      };
    });
  };

  const carSlots = generateSlots("cars");
  const bikeSlots = generateSlots("bikes");
  const currentSlots = activeTab === "cars" ? carSlots : bikeSlots;

  const handleSlotClick = (slot) => {
    if (slot.status === "OCCUPIED") {
      // Determine deterministic floor
      const num = slot.vehicle.bookingId
        ? parseInt(slot.vehicle.bookingId.replace(/\D/g, "")) || 42
        : 12;
      const floor = (num % 3) + 1;

      setSelectedSlot({
        ...slot,
        floorNumber: floor,
        parkingSlot: `S-${slot.id + 1}`,
      });
      setIsDrawerOpen(true);
    } else if (slot.status === "RESERVED") {
      alert("This slot is reserved for VIP/Booked reservation.");
    } else {
      alert("This slot is currently empty and available.");
    }
  };

  const formatDate = (dateStr) => {
    if (!dateStr) return "N/A";
    const date = new Date(dateStr);
    return date.toLocaleString("en-IN", {
      day: "2-digit",
      month: "short",
      hour: "2-digit",
      minute: "2-digit",
      hour12: true,
    });
  };

  return (
    <AdminLayout>
      {/* Back button and title */}
      <div className="flex items-center gap-3 mb-6">
        <button
          onClick={() => navigate("/parkings")}
          className="p-2 bg-slate-900 border border-slate-800 text-slate-405 hover:text-white rounded-xl transition-all cursor-pointer"
        >
          <ArrowLeft size={16} />
        </button>
        <div>
          <span className="text-[10px] text-slate-500 font-bold uppercase tracking-wider block">
            Parking Details
          </span>
          <h1 className="text-xl font-bold text-white tracking-tight flex items-center gap-2">
            {parking.name}
          </h1>
        </div>
      </div>

      {/* Hero Overview */}
      <div className="p-6 rounded-3xl bg-gradient-to-r from-slate-900 via-indigo-950 to-slate-900 border border-slate-800 shadow-xl mb-8 flex flex-col md:flex-row md:items-center justify-between gap-6">
        <div>
          <span
            className={`px-3 py-1 rounded-full text-xs font-bold uppercase tracking-wider ${
              parking.active
                ? "bg-green-500/10 text-green-400"
                : "bg-red-500/10 text-red-400"
            }`}
          >
            {parking.active ? "Active Lot" : "Inactive"}
          </span>
          <h2 className="text-2xl font-black text-white mt-3 flex items-center gap-2">
            {parking.name}
          </h2>
          <p className="text-slate-400 text-xs mt-1.5 flex items-center gap-1.5">
            <MapPin size={14} className="text-blue-400" />
            <span>{parking.location}</span>
          </p>
        </div>

        <div className="flex flex-wrap gap-3">
          <button
            onClick={() => navigate(`/parkings/edit/${parking.id}`)}
            className="flex items-center gap-1.5 px-4 py-2.5 bg-slate-800 hover:bg-slate-750 text-slate-200 hover:text-white font-bold text-xs rounded-xl border border-slate-700 transition-all cursor-pointer"
          >
            <Edit3 size={14} />
            <span>Edit Parking</span>
          </button>

          <button
            onClick={() => navigate(`/parkings/${parking.id}/tariffs`)}
            className="flex items-center gap-1.5 px-4 py-2.5 bg-blue-600 hover:bg-blue-500 text-white font-bold text-xs rounded-xl transition-all cursor-pointer"
          >
            <CreditCard size={14} />
            <span>Manage Tariffs</span>
          </button>

          <button
            onClick={() => setDeleteModalOpen(true)}
            className="flex items-center gap-1.5 px-4 py-2.5 bg-red-950 hover:bg-red-900 text-red-400 hover:text-red-300 font-bold text-xs rounded-xl border border-red-900/50 transition-all cursor-pointer"
          >
            <Trash2 size={14} />
            <span>Delete Parking</span>
          </button>
        </div>
      </div>

      {/* Lot Occupancy summary */}
      <div
        className={`grid grid-cols-1 ${parking.twoWheelerCapacity > 0 ? "md:grid-cols-3" : "md:grid-cols-2"} gap-6 mb-8`}
      >
        <div className="p-5 rounded-2xl bg-slate-900 border border-slate-800/80">
          <div className="text-[10px] text-slate-500 font-bold uppercase tracking-wider">
            Car Space Availability
          </div>
          <h3 className="text-3xl font-extrabold text-cyan-400 mt-2">
            {parking.fourWheelerAvailable} slots
          </h3>
          <p className="text-xs text-slate-400 mt-2">
            Out of{" "}
            <span className="font-semibold text-slate-202 font-mono">
              {parking.fourWheelerCapacity}
            </span>{" "}
            total slots
          </p>
        </div>

        {parking.twoWheelerCapacity > 0 && (
          <div className="p-5 rounded-2xl bg-slate-900 border border-slate-800/80">
            <div className="text-[10px] text-slate-500 font-bold uppercase tracking-wider">
              Bike Space Availability
            </div>
            <h3 className="text-3xl font-extrabold text-cyan-400 mt-2">
              {parking.twoWheelerAvailable} slots
            </h3>
            <p className="text-xs text-slate-400 mt-2">
              Out of{" "}
              <span className="font-semibold text-slate-202 font-mono">
                {parking.twoWheelerCapacity}
              </span>{" "}
              total slots
            </p>
          </div>
        )}
      </div>

      {/* Parking Information */}

      <div className="mb-8 rounded-3xl bg-slate-900 border border-slate-800 shadow-lg p-6">
        <h2 className="text-xl font-bold text-white mb-6">
          Parking Information
        </h2>

        <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-5">
          <div className="bg-slate-950 rounded-2xl border border-slate-800 p-4">
            <p className="text-xs text-slate-500 uppercase font-bold">
              Location
            </p>
            <p className="mt-2 text-white font-semibold">{parking.location}</p>
          </div>

          <div className="bg-slate-950 rounded-2xl border border-slate-800 p-4">
            <p className="text-xs text-slate-500 uppercase font-bold">
              Latitude
            </p>
            <p className="mt-2 text-cyan-400 font-mono">{parking.latitude}</p>
          </div>

          <div className="bg-slate-950 rounded-2xl border border-slate-800 p-4">
            <p className="text-xs text-slate-500 uppercase font-bold">
              Longitude
            </p>
            <p className="mt-2 text-cyan-400 font-mono">{parking.longitude}</p>
          </div>

          <div className="bg-slate-950 rounded-2xl border border-slate-800 p-4">
            <p className="text-xs text-slate-500 uppercase font-bold">
              Booking Capacity (Cars)
            </p>
            <p className="mt-2 text-white text-xl font-bold">
              {parking.bookingCapacityCars}
            </p>
          </div>

          <div className="bg-slate-950 rounded-2xl border border-slate-800 p-4">
            <p className="text-xs text-slate-500 uppercase font-bold">
              Booking Capacity (Bikes)
            </p>
            <p className="mt-2 text-white text-xl font-bold">
              {parking.bookingCapacityBikes}
            </p>
          </div>

          <div className="bg-slate-950 rounded-2xl border border-slate-800 p-4">
            <p className="text-xs text-slate-500 uppercase font-bold">Status</p>

            <span
              className={`inline-flex mt-2 px-3 py-1 rounded-full text-xs font-bold ${
                parking.active
                  ? "bg-green-500/20 text-green-400"
                  : "bg-red-500/20 text-red-400"
              }`}
            >
              {parking.active ? "ACTIVE" : "INACTIVE"}
            </span>
          </div>

          <div className="bg-slate-950 rounded-2xl border border-slate-800 p-4">
            <p className="text-xs text-slate-500 uppercase font-bold">
              Pricing
            </p>

            <button
              onClick={() => navigate(`/parkings/${parking.id}/tariffs`)}
              className="mt-3 px-4 py-2 rounded-xl bg-cyan-600 hover:bg-cyan-500 text-white font-semibold"
            >
              View Tariffs
            </button>
          </div>

          <div className="bg-slate-950 rounded-2xl border border-slate-800 p-4">
            <p className="text-xs text-slate-500 uppercase font-bold">
              Bike Deposit
            </p>
            <p className="mt-2 text-purple-400 text-xl font-bold">
              ₹{parking.bikeAssuranceDeposit}
            </p>
          </div>

          <div className="bg-slate-950 rounded-2xl border border-slate-800 p-4">
            <p className="text-xs text-slate-500 uppercase font-bold">
              Car Deposit
            </p>
            <p className="mt-2 text-purple-400 text-xl font-bold">
              ₹{parking.carAssuranceDeposit}
            </p>
          </div>

          <div className="bg-slate-950 rounded-2xl border border-slate-800 p-4 md:col-span-2">
            <p className="text-xs text-slate-500 uppercase font-bold">
              Booking Window
            </p>

            <p className="mt-2 text-white font-semibold">
              {formatDate(parking.bookingWindowStart)}
              {"  "}→{"  "}
              {formatDate(parking.bookingWindowEnd)}
            </p>
          </div>
        </div>
      </div>

      {/* Bookings Table for this Parking Lot */}
      <div className="p-6 rounded-2xl bg-slate-900 border border-slate-800/80 mb-8">
        <div className="flex items-center justify-between mb-4">
          <h2 className="text-xl font-bold text-white">
            Bookings for this Lot
          </h2>
          <div className="relative">
            <input
              type="text"
              placeholder="Search by vehicle number..."
              value={vehicleSearch}
              onChange={(e) => setVehicleSearch(e.target.value)}
              className="w-48 pl-9 pr-3 py-2 bg-slate-950 border border-slate-800 focus:border-slate-700 focus:outline-none rounded-xl text-slate-205 text-xs"
            />
            <Search
              className="absolute left-3 top-2.5 text-slate-500"
              size={14}
            />
          </div>
        </div>
        {filteredLotBookings.length > 0 ? (
          <div className="overflow-x-auto">
            <table className="w-full text-left border-collapse text-xs sm:text-sm">
              <thead className="sticky top-0 bg-slate-900 z-10 border-b border-slate-800 text-slate-400 font-bold uppercase tracking-wider">
                <tr>
                  <th className="p-2">Booking ID</th>
                  <th className="p-2">Vehicle</th>
                  <th className="p-2">Floor / Slot</th>
                  <th className="p-2">Status</th>
                  <th className="p-2">Type</th>
                  <th className="p-2">Payment</th>
                  <th className="p-2">Time</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-850/80 text-slate-300">
                {filteredLotBookings.map((booking) => (
                  <tr
                    key={booking.id}
                    className="hover:bg-slate-850/30 cursor-pointer transition-colors"
                    onClick={() => navigate(`/bookings/${booking.bookingId}`)}
                  >
                    <td className="p-2 font-mono font-bold text-slate-100">
                      {booking.bookingId}
                    </td>
                    <td className="p-2 font-mono">{booking.vehicleNumber}</td>
                    <td className="p-2">
                      <span className="text-xs bg-slate-950 px-2.5 py-1 rounded-md text-slate-300 font-medium border border-slate-800">
                        L{getFloorLevel(booking.bookingId)} / S-
                        {booking.bookingId
                          ? ((parseInt(booking.bookingId.replace(/\D/g, "")) ||
                              42) %
                              15) +
                            1
                          : "-"}
                      </span>
                    </td>
                    <td className="p-2">
                      <span
                        className={`px-2.5 py-0.5 rounded-full text-[10px] font-bold uppercase tracking-wider ${booking.status === "ACTIVE" ? "bg-green-500/10 text-green-400" : booking.status === "COMPLETED" ? "bg-blue-500/10 text-blue-400" : booking.status === "CANCELLED" ? "bg-red-500/10 text-red-400" : "bg-slate-800 text-slate-400"}`}
                      >
                        {booking.status}
                      </span>
                    </td>
                    <td className="p-2">
                      <span
                        className={`px-2.5 py-0.5 rounded-md text-[10px] font-bold ${booking.type === "WALKIN" ? "bg-purple-500/10 text-purple-400" : "bg-cyan-500/10 text-cyan-400"}`}
                      >
                        {booking.type}
                      </span>
                    </td>
                    <td className="p-2 uppercase text-slate-400 text-xs">
                      {booking.paymentMode || "N/A"}
                    </td>
                    <td className="p-2 text-slate-200 text-xs">
                      {booking.startTime
                        ? new Date(booking.startTime).toLocaleString()
                        : "-"}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        ) : lotBookings.length === 0 ? (
          <p className="p-12 text-center text-slate-500 font-medium">
            No bookings found for this parking lot.
          </p>
        ) : (
          <p className="p-12 text-center text-slate-500 font-medium">
            No matching bookings found.
          </p>
        )}
      </div>

      {/* Slot Details Side Drawer */}
      <Drawer
        isOpen={isDrawerOpen}
        onClose={() => setIsDrawerOpen(false)}
        title="Slot Occupancy Details"
      >
        {selectedSlot && selectedSlot.vehicle && (
          <div className="space-y-6">
            {/* Slot Position */}
            <div className="grid grid-cols-2 gap-4">
              <div className="p-3 bg-slate-950 rounded-xl text-center border border-slate-850">
                <span className="text-[9px] text-slate-500 font-bold block">
                  FLOOR LEVEL
                </span>
                <span className="text-lg font-black text-cyan-400">
                  Level {selectedSlot.floorNumber}
                </span>
              </div>
              <div className="p-3 bg-slate-950 rounded-xl text-center border border-slate-850">
                <span className="text-[9px] text-slate-500 font-bold block">
                  SLOT LABEL
                </span>
                <span className="text-lg font-black text-cyan-400">
                  {selectedSlot.parkingSlot}
                </span>
              </div>
            </div>

            {/* License plate banner */}
            <div className="text-center py-6 px-4 rounded-2xl bg-gradient-to-tr from-slate-900 to-indigo-950 border border-slate-850 shadow-inner">
              <span className="text-[10px] text-slate-500 font-bold uppercase tracking-wider block mb-1">
                Parked Vehicle
              </span>
              <span className="text-2xl font-black font-mono tracking-widest text-white">
                {selectedSlot.vehicle.vehicleNumber}
              </span>
            </div>

            {/* Owner contact details */}
            <div className="p-5 rounded-2xl bg-slate-950 border border-slate-855 space-y-4">
              <h4 className="text-xs font-black uppercase text-slate-450 tracking-wider flex items-center gap-1.5">
                <User size={14} className="text-blue-400" />
                <span>Contact Information</span>
              </h4>
              <div className="space-y-2.5 text-xs text-slate-300">
                <div className="flex justify-between">
                  <span className="text-slate-500 font-semibold">
                    User Contact:
                  </span>
                  <span className="text-slate-202 font-mono font-medium">
                    {selectedSlot.vehicle.phone || "Walk-In Customer"}
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-slate-500 font-semibold">
                    Booking ID:
                  </span>
                  <span className="text-slate-202 font-mono font-medium">
                    {selectedSlot.vehicle.bookingId}
                  </span>
                </div>
              </div>
            </div>

            {/* Timing timestamps */}
            <div className="p-5 rounded-2xl bg-slate-950 border border-slate-855 space-y-4">
              <h4 className="text-xs font-black uppercase text-slate-455 tracking-wider flex items-center gap-1.5">
                <Clock size={14} className="text-purple-400" />
                <span>Timing Records</span>
              </h4>
              <div className="space-y-2.5 text-xs text-slate-300">
                <div className="flex justify-between">
                  <span className="text-slate-500 font-semibold">
                    Entry Time:
                  </span>
                  <span className="text-slate-202">
                    {formatDate(selectedSlot.vehicle.entryTime)}
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-slate-500 font-semibold">
                    Expected Start:
                  </span>
                  <span className="text-slate-202">
                    {formatDate(selectedSlot.vehicle.startTime)}
                  </span>
                </div>
              </div>
            </div>

            {/* Billing Summary */}
            <div className="p-5 rounded-2xl bg-slate-950 border border-slate-855 space-y-4">
              <h4 className="text-xs font-black uppercase text-slate-455 tracking-wider flex items-center gap-1.5">
                <CreditCard size={14} className="text-emerald-400" />
                <span>Payment Accrual</span>
              </h4>
              <div className="space-y-2.5 text-xs text-slate-300">
                <div className="flex justify-between">
                  <span className="text-slate-500 font-semibold">
                    Accrued Amount:
                  </span>
                  <span className="text-slate-202 font-bold">
                    ₹{selectedSlot.vehicle.amount}
                  </span>
                </div>
                <div className="flex justify-between">
                  <span className="text-slate-500 font-semibold">
                    Payment Mode:
                  </span>
                  <span className="text-slate-202 uppercase font-medium">
                    {selectedSlot.vehicle.paymentMode || "N/A"}
                  </span>
                </div>
              </div>
            </div>
          </div>
        )}
      </Drawer>
      <Modal
        isOpen={deleteModalOpen}
        onClose={() => setDeleteModalOpen(false)}
        title="Delete Parking"
      >
        <div className="space-y-6">
          <p className="text-slate-300">
            Are you sure you want to delete
            <span className="font-bold text-white"> {parking.name}</span>?
          </p>

          <p className="text-sm text-red-400">This action cannot be undone.</p>

          <div className="flex justify-end gap-3">
            <button
              onClick={() => setDeleteModalOpen(false)}
              className="px-5 py-2 rounded-xl bg-slate-800 hover:bg-slate-700 text-slate-200"
            >
              Cancel
            </button>

            <button
              onClick={deleteParking}
              className="px-5 py-2 rounded-xl bg-red-600 hover:bg-red-500 text-white"
            >
              Delete Parking
            </button>
          </div>
        </div>
      </Modal>
    </AdminLayout>
  );
}
