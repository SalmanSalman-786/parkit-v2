import { useEffect, useState } from "react";
import { useNavigate, useParams } from "react-router-dom";
import {
  Car,
  Bike,
  CreditCard,
  Receipt,
  Phone,
  MapPin,
  Clock,
  ArrowLeft,
} from "lucide-react";

import AdminLayout from "../layouts/AdminLayout";
import api from "../services/api";

function formatDate(date) {
  if (!date) return "-";

  return new Date(date).toLocaleString("en-IN", {
    day: "2-digit",
    month: "short",
    year: "numeric",
    hour: "2-digit",
    minute: "2-digit",
  });
}

export default function BookingDetails() {
  const { bookingId } = useParams();
  const navigate = useNavigate();

  const [booking, setBooking] = useState(null);

  useEffect(() => {
    loadBooking();
  }, []);

  const loadBooking = async () => {
    try {
      const token = localStorage.getItem("accessToken");

      const res = await api.get(`/admin/bookings/${bookingId}`, {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      });

      setBooking(res.data);
    } catch (err) {
      console.error(err);
    }
  };

  if (!booking) {
    return (
      <AdminLayout>
        <div className="flex items-center justify-center h-96">
          <p className="text-slate-400 text-lg">Loading booking...</p>
        </div>
      </AdminLayout>
    );
  }

  return (
    <AdminLayout>
      {/* Header */}
      <div className="mb-8">
        <button
          onClick={() => navigate("/bookings")}
          className="flex items-center gap-2 text-slate-400 hover:text-white transition mb-6"
        >
          <ArrowLeft size={18} />
          Back to Bookings
        </button>

        <div className="rounded-3xl bg-slate-900 border border-slate-800 p-8">
          <div className="flex justify-between items-start">
            <div>
              <h1 className="text-3xl font-bold text-white">Booking Details</h1>

              <p className="text-slate-400 mt-2">{booking.bookingId}</p>
            </div>

            <span
              className={`px-4 py-2 rounded-full text-sm font-bold ${
                booking.status === "ACTIVE"
                  ? "bg-green-500/10 text-green-400"
                  : booking.status === "COMPLETED"
                    ? "bg-blue-500/10 text-blue-400"
                    : booking.status === "CANCELLED"
                      ? "bg-red-500/10 text-red-400"
                      : "bg-yellow-500/10 text-yellow-400"
              }`}
            >
              {booking.status}
            </span>
          </div>
        </div>
      </div>
      {/* Summary Cards */}
      <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-4 gap-6 mb-8">
        {/* Vehicle */}
        <div className="rounded-3xl bg-slate-900 border border-slate-800 p-6">
          <div className="flex items-center gap-3 mb-4">
            {booking.vehicleType === "FOUR_WHEELER" ? (
              <Car className="text-cyan-400" size={22} />
            ) : (
              <Bike className="text-cyan-400" size={22} />
            )}

            <span className="text-slate-400 font-medium">Vehicle</span>
          </div>

          <h2 className="text-2xl font-bold text-white">
            {booking.vehicleNumber}
          </h2>

          <p className="text-slate-500 mt-2">
            {booking.vehicleType === "FOUR_WHEELER"
              ? "Four Wheeler"
              : "Two Wheeler"}
          </p>
        </div>

        {/* Amount */}
        <div className="rounded-3xl bg-slate-900 border border-slate-800 p-6">
          <div className="flex items-center gap-3 mb-4">
            <CreditCard className="text-green-400" size={22} />

            <span className="text-slate-400 font-medium">Booking Amount</span>
          </div>

          <h2 className="text-2xl font-bold text-white">₹{booking.amount}</h2>
        </div>

        {/* Fine */}
        <div className="rounded-3xl bg-slate-900 border border-slate-800 p-6">
          <div className="flex items-center gap-3 mb-4">
            <Receipt className="text-red-400" size={22} />

            <span className="text-slate-400 font-medium">Fine</span>
          </div>

          <h2 className="text-2xl font-bold text-white">
            ₹{booking.fineAmount || 0}
          </h2>
        </div>

        {/* Payment */}
        {/* Fine Payment */}
        <div className="rounded-3xl bg-slate-900 border border-slate-800 p-6">
          <div className="flex items-center gap-3 mb-4">
            <CreditCard className="text-yellow-400" size={22} />

            <span className="text-slate-400 font-medium">Fine Payment</span>
          </div>

          <h2 className="text-xl font-bold text-white">
            {booking.fineAmount <= 0
              ? "Not Applicable"
              : booking.finePaid
                ? booking.finePaymentMode
                : "Pending"}
          </h2>
        </div>
      </div>
      {/* Booking Information */}
      <div className="rounded-3xl bg-slate-900 border border-slate-800 p-8 mb-8">
        <h2 className="text-xl font-bold text-white mb-6">
          Booking Information
        </h2>

        <div className="grid grid-cols-1 md:grid-cols-2 xl:grid-cols-3 gap-8">
          <div>
            <p className="text-slate-500 text-sm">Booking ID</p>
            <p className="text-white font-semibold mt-2">{booking.bookingId}</p>
          </div>

          <div>
            <p className="text-slate-500 text-sm">Vehicle Number</p>
            <p className="text-white font-semibold mt-2">
              {booking.vehicleNumber}
            </p>
          </div>

          <div>
            <p className="text-slate-500 text-sm">Vehicle Type</p>
            <p className="text-white font-semibold mt-2">
              {booking.vehicleType === "FOUR_WHEELER"
                ? "Four Wheeler"
                : "Two Wheeler"}
            </p>
          </div>

          <div>
            <p className="text-slate-500 text-sm">Parking</p>
            <div className="flex items-center gap-2 mt-2">
              <MapPin size={16} className="text-cyan-400" />
              <span className="text-white font-semibold">
                {booking.parkingName}
              </span>
            </div>
          </div>

          <div>
            <p className="text-slate-500 text-sm">Phone Number</p>
            <div className="flex items-center gap-2 mt-2">
              <Phone size={16} className="text-green-400" />
              <span className="text-white font-semibold">
                {booking.phoneNumber || "-"}
              </span>
            </div>
          </div>

          <div>
            <p className="text-slate-500 text-sm">Status</p>

            <span
              className={`inline-block mt-2 px-3 py-1 rounded-full text-xs font-bold ${
                booking.status === "ACTIVE"
                  ? "bg-green-500/10 text-green-400"
                  : booking.status === "COMPLETED"
                    ? "bg-blue-500/10 text-blue-400"
                    : booking.status === "CANCELLED"
                      ? "bg-red-500/10 text-red-400"
                      : "bg-yellow-500/10 text-yellow-400"
              }`}
            >
              {booking.status}
            </span>
          </div>
        </div>
      </div>

      {/* Booking Timeline */}
      <div className="rounded-3xl bg-slate-900 border border-slate-800 p-8 mb-8">
        <h2 className="text-xl font-bold text-white mb-6">Booking Timeline</h2>

        <div className="space-y-6">
          {/* Start Time */}
          <div className="flex items-start gap-4">
            <div className="w-12 h-12 rounded-xl bg-cyan-500/10 flex items-center justify-center">
              <Clock className="text-cyan-400" size={20} />
            </div>

            <div>
              <p className="text-slate-500 text-sm">Booking Start Time</p>

              <p className="text-white font-semibold mt-1">
                {formatDate(booking.startTime)}
              </p>
            </div>
          </div>

          {/* Entry Time */}
          <div className="flex items-start gap-4">
            <div className="w-12 h-12 rounded-xl bg-green-500/10 flex items-center justify-center">
              <Car className="text-green-400" size={20} />
            </div>

            <div>
              <p className="text-slate-500 text-sm">Entry Time</p>

              <p className="text-white font-semibold mt-1">
                {formatDate(booking.entryTime)}
              </p>
            </div>
          </div>

          {/* Exit Time */}
          <div className="flex items-start gap-4">
            <div className="w-12 h-12 rounded-xl bg-red-500/10 flex items-center justify-center">
              <Receipt className="text-red-400" size={20} />
            </div>

            <div>
              <p className="text-slate-500 text-sm">Exit Time</p>

              <p className="text-white font-semibold mt-1">
                {formatDate(booking.exitTime)}
              </p>
            </div>
          </div>
        </div>
      </div>
      {/* Actions */}
      <div className="flex justify-end">
        <button
          onClick={() => navigate("/bookings")}
          className="px-6 py-3 rounded-xl bg-slate-800 hover:bg-slate-700 text-white font-semibold transition"
        >
          Back to Bookings
        </button>
      </div>
    </AdminLayout>
  );
}
