import { useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import AdminLayout from "../layouts/AdminLayout";
import api from "../services/api";

export default function UserDetails() {
  const { id } = useParams();

  const [data, setData] = useState(null);

  useEffect(() => {
    loadUser();
  }, [id]);

  const loadUser = async () => {
    try {
      const res = await api.get(`/admin/users/${id}`);

      setData(res.data);
    } catch (err) {
      console.error(err);
    }
  };

  if (!data) {
    return (
      <AdminLayout>
        <div className="flex items-center justify-center h-[60vh]">
          <div className="text-center">
            <div className="w-12 h-12 border-4 border-cyan-500 border-t-transparent rounded-full animate-spin mx-auto"></div>
            <p className="mt-4 text-slate-400">Loading User Details...</p>
          </div>
        </div>
      </AdminLayout>
    );
  }

  const user = data?.user;

  return (
    <AdminLayout>
      {/* Profile Header */}

      <div className="mb-8 rounded-3xl bg-slate-900 border border-slate-800 p-8 shadow-lg">
        <div className="flex items-center gap-6">
          <div className="w-24 h-24 rounded-2xl bg-gradient-to-br from-cyan-500 to-blue-600 flex items-center justify-center text-4xl font-extrabold text-white shadow-lg">
            {user.name?.charAt(0)?.toUpperCase()}
          </div>

          <div>
            <h1 className="text-3xl font-bold text-white">{user.name}</h1>

            <p className="text-slate-400 mt-2 text-lg">📱 {user.phoneNumber}</p>

            <p className="text-cyan-400 mt-3 text-sm">Registered ParkIt User</p>
          </div>
        </div>
      </div>

      {/* Statistics */}

      <div className="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
        <div className="bg-slate-900 border border-slate-800 rounded-2xl p-6 text-center">
          <p className="text-slate-400 text-sm">Total Vehicles</p>

          <h2 className="text-5xl font-bold text-cyan-400 mt-4">
            {user.vehicles?.length || 0}
          </h2>
        </div>

        <div className="bg-slate-900 border border-slate-800 rounded-2xl p-6 text-center">
          <p className="text-slate-400 text-sm">Total Bookings</p>

          <h2 className="text-5xl font-bold text-purple-400 mt-4">
            {data.bookings.length}
          </h2>
        </div>

        <div className="bg-slate-900 border border-slate-800 rounded-2xl p-6 text-center">
          <p className="text-slate-400 text-sm">Total Spent</p>

          <h2 className="text-5xl font-bold text-green-400 mt-4">
            ₹{data.totalSpent}
          </h2>
        </div>
      </div>

      {/* Vehicles */}

      <h2 className="text-2xl font-bold text-white mb-6">
        Registered Vehicles
      </h2>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 mb-10">
        {user.vehicles?.length > 0 ? (
          user.vehicles.map((vehicle, index) => (
            <div
              key={index}
              className="bg-slate-900 border border-slate-800 rounded-2xl p-6 hover:border-cyan-500 transition-all duration-300"
            >
              <div className="text-xl font-bold text-white">
                {vehicle.vehicleNumber}
              </div>

              <p className="text-slate-400 mt-2 text-sm">Registered Vehicle</p>
            </div>
          ))
        ) : (
          <div className="col-span-full bg-slate-900 border border-slate-800 rounded-2xl p-8 text-center">
            <p className="text-slate-500">No registered vehicles found.</p>
          </div>
        )}
      </div>

      {/* Booking History */}

      <h2 className="text-2xl font-bold text-white mb-6">Booking History</h2>

      <div className="bg-slate-900 border border-slate-800 rounded-2xl overflow-hidden">
        <table
          style={{
            width: "100%",
            borderCollapse: "collapse",
          }}
        >
          <thead>
            <tr className="bg-slate-950">
              <th className="px-5 py-4 text-left text-sm font-semibold text-slate-400">
                Booking ID
              </th>
              <th className="px-5 py-4 text-left text-sm font-semibold text-slate-400">
                Vehicle
              </th>
              <th className="px-5 py-4 text-left text-sm font-semibold text-slate-400">
                Parking
              </th>
              <th className="px-5 py-4 text-left text-sm font-semibold text-slate-400">
                Amount
              </th>
              <th className="px-5 py-4 text-left text-sm font-semibold text-slate-400">
                Status
              </th>
              <th className="px-5 py-4 text-left text-sm font-semibold text-slate-400">
                Start Time
              </th>
            </tr>
          </thead>

          <tbody>
            {data.bookings.length > 0 ? (
              data.bookings.map((booking) => (
                <tr
                  key={booking.id}
                  className="border-t border-slate-800 hover:bg-slate-800/40 transition-colors"
                >
                  <td className="px-5 py-4 text-slate-300">
                    {booking.bookingId}
                  </td>

                  <td className="px-5 py-4 text-slate-300">
                    {booking.vehicleNumber}
                  </td>

                  <td className="px-5 py-4 text-slate-300">
                    {booking.parkingName}
                  </td>

                  <td className="px-5 py-4 text-slate-300">
                    ₹{Number(booking.amount).toFixed(2)}
                  </td>

                  <td className="px-5 py-4 text-slate-300">
                    <span
                      className={`px-3 py-1 rounded-full text-xs font-semibold ${
                        booking.status === "COMPLETED"
                          ? "bg-green-500/20 text-green-400"
                          : booking.status === "ACTIVE"
                            ? "bg-blue-500/20 text-blue-400"
                            : booking.status === "CANCELLED"
                              ? "bg-red-500/20 text-red-400"
                              : "bg-yellow-500/20 text-yellow-400"
                      }`}
                    >
                      {booking.status}
                    </span>
                  </td>

                  <td className="px-5 py-4 text-slate-300">
                    {new Date(booking.startTime).toLocaleString("en-IN")}
                  </td>
                </tr>
              ))
            ) : (
              <tr>
                <td
                  colSpan={6}
                  className="px-6 py-10 text-center text-slate-500"
                >
                  No booking history available.
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>
    </AdminLayout>
  );
}
