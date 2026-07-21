import { useEffect, useState } from "react";
import {
  MapPin,
  Car,
  CalendarDays,
  ImagePlus,
  Save,
  X,
  CheckCircle,
} from "lucide-react";
import { useParams, useNavigate } from "react-router-dom";
import AdminLayout from "../layouts/AdminLayout";
import api from "../services/api";

export default function EditParking() {
  const { id } = useParams();

  const navigate = useNavigate();

  const [parking, setParking] = useState(null);
  const [imageFile, setImageFile] = useState(null);
  const [saving, setSaving] = useState(false);

  const inputClass =
    "w-full rounded-xl bg-slate-950 border border-slate-800 px-4 py-3 text-white placeholder-slate-500 focus:border-cyan-500 focus:outline-none transition";

  const labelClass = "block mb-2 text-sm font-semibold text-slate-400";

  useEffect(() => {
    loadParking();
  }, []);

  const loadParking = async () => {
    try {
      const res = await api.get(`/parking/${id}`);
      setParking(res.data);
    } catch (err) {
      console.error(err);
      alert("Failed to load parking.");
    }
  };

  const updateParking = async (e) => {
    e.preventDefault();
    if (saving) return;

    if (!parking.name.trim()) {
      alert("Please enter parking name");
      return;
    }

    if (!parking.location.trim()) {
      alert("Please enter parking location");
      return;
    }

    if (!parking.latitude) {
      alert("Please enter latitude");
      return;
    }

    if (!parking.longitude) {
      alert("Please enter longitude");
      return;
    }

    if (parking.twoWheelerCapacity <= 0) {
      alert("Invalid bike capacity");
      return;
    }

    if (parking.fourWheelerCapacity <= 0) {
      alert("Invalid car capacity");
      return;
    }

    if (parking.bookingCapacityBikes > parking.twoWheelerCapacity) {
      alert("Bike booking capacity exceeds total capacity");
      return;
    }

    if (parking.bookingCapacityCars > parking.fourWheelerCapacity) {
      alert("Car booking capacity exceeds total capacity");
      return;
    }

    if (
      new Date(parking.bookingWindowEnd) < new Date(parking.bookingWindowStart)
    ) {
      alert("Booking end date cannot be before booking start date");
      return;
    }

    setSaving(true);

    try {
      const token = localStorage.getItem("accessToken");

      let updatedParking = { ...parking };

      if (imageFile) {
        const formData = new FormData();

        formData.append("file", imageFile);

        const uploadResponse = await api.post("/parking/upload", formData, {
          headers: {
            Authorization: `Bearer ${token}`,
            "Content-Type": "multipart/form-data",
          },
        });

        updatedParking.imageUrl = uploadResponse.data;
      }

      await api.put(`/parking/${id}`, updatedParking, {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      });

      alert("Parking updated successfully.");
      setSaving(false);

      navigate(`/parkings/${id}`);
    } catch (err) {
      setSaving(false);
      console.error(err);

      alert("Failed to update parking.");
    }
  };

  if (!parking) {
    return (
      <AdminLayout>
        <div className="flex justify-center items-center h-96">
          <div className="text-slate-400 text-lg">Loading parking...</div>
        </div>
      </AdminLayout>
    );
  }

  return (
    <AdminLayout>
      {/* Header */}

      <div className="mb-8">
        <h1 className="text-3xl font-extrabold text-white">Edit Parking</h1>

        <p className="text-slate-400 mt-2">
          Update parking information and configuration.
        </p>
      </div>

      <form onSubmit={updateParking}>
        <div className="space-y-8">
          {/* Basic Information */}
          <div className="rounded-2xl border border-slate-800 bg-slate-900 p-6">
            <div className="flex items-center gap-3 mb-6">
              <MapPin className="text-cyan-400" size={22} />
              <h2 className="text-xl font-bold text-white">
                Basic Information
              </h2>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <label className={labelClass}>Parking Name</label>

                <input
                  className={inputClass}
                  placeholder="Parking Name"
                  value={parking.name}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      name: e.target.value,
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Location</label>

                <input
                  className={inputClass}
                  placeholder="Parking Location"
                  value={parking.location}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      location: e.target.value,
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Latitude</label>

                <input
                  className={inputClass}
                  type="number"
                  step="0.000001"
                  placeholder="Latitude"
                  value={parking.latitude}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      latitude: e.target.value,
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Longitude</label>

                <input
                  className={inputClass}
                  type="number"
                  step="0.000001"
                  placeholder="Longitude"
                  value={parking.longitude}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      longitude: e.target.value,
                    })
                  }
                />
              </div>
            </div>
          </div>

          {/* Capacity */}

          <div className="rounded-2xl border border-slate-800 bg-slate-900 p-6">
            <div className="flex items-center gap-3 mb-6">
              <Car className="text-cyan-400" size={22} />

              <h2 className="text-xl font-bold text-white">Capacity</h2>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <label className={labelClass}>Two Wheeler Capacity</label>

                <input
                  className={inputClass}
                  type="number"
                  value={parking.twoWheelerCapacity}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      twoWheelerCapacity: Number(e.target.value),
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Four Wheeler Capacity</label>

                <input
                  className={inputClass}
                  type="number"
                  value={parking.fourWheelerCapacity}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      fourWheelerCapacity: Number(e.target.value),
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Booking Capacity (Cars)</label>

                <input
                  className={inputClass}
                  type="number"
                  value={parking.bookingCapacityCars}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      bookingCapacityCars: Number(e.target.value),
                    })
                  }
                />
              </div>
              <div>
                <label className={labelClass}>Booking Capacity (Bikes)</label>

                <input
                  className={inputClass}
                  type="number"
                  value={parking.bookingCapacityBikes}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      bookingCapacityBikes: Number(e.target.value),
                    })
                  }
                />
              </div>
            </div>
          </div>

          {/* Assurance Deposits */}

          <div className="rounded-2xl border border-slate-800 bg-slate-900 p-6">
            <div className="flex items-center gap-3 mb-6">
              <Save className="text-green-400" size={22} />

              <h2 className="text-xl font-bold text-white">
                Assurance Deposits
              </h2>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <label className={labelClass}>Bike Deposit</label>

                <input
                  className={inputClass}
                  type="number"
                  value={parking.bikeAssuranceDeposit || 0}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      bikeAssuranceDeposit: Number(e.target.value),
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Car Deposit</label>

                <input
                  className={inputClass}
                  type="number"
                  value={parking.carAssuranceDeposit || 0}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      carAssuranceDeposit: Number(e.target.value),
                    })
                  }
                />
              </div>
            </div>
          </div>

          {/* Booking Window */}

          <div className="rounded-2xl border border-slate-800 bg-slate-900 p-6">
            <div className="flex items-center gap-3 mb-6">
              <CalendarDays className="text-purple-400" size={22} />

              <h2 className="text-xl font-bold text-white">Booking Window</h2>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <label className={labelClass}>Booking Window Start</label>

                <input
                  type="date"
                  className={inputClass}
                  value={
                    parking.bookingWindowStart
                      ? parking.bookingWindowStart.substring(0, 10)
                      : ""
                  }
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      bookingWindowStart: e.target.value,
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Booking Window End</label>

                <input
                  type="date"
                  className={inputClass}
                  value={
                    parking.bookingWindowEnd
                      ? parking.bookingWindowEnd.substring(0, 10)
                      : ""
                  }
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      bookingWindowEnd: e.target.value,
                    })
                  }
                />
              </div>
            </div>
          </div>

          {/* Status */}

          <div className="rounded-2xl border border-slate-800 bg-slate-900 p-6">
            <div className="flex items-center gap-3 mb-6">
              <CheckCircle className="text-emerald-400" size={22} />

              <h2 className="text-xl font-bold text-white">Parking Status</h2>
            </div>

            <label className="flex items-center gap-3 cursor-pointer">
              <input
                type="checkbox"
                checked={parking.active}
                onChange={(e) =>
                  setParking({
                    ...parking,
                    active: e.target.checked,
                  })
                }
                className="w-5 h-5 accent-emerald-500"
              />

              <span className="text-slate-300 font-medium">Parking Active</span>
            </label>
          </div>

          {/* Parking Image */}

          <div className="rounded-2xl border border-slate-800 bg-slate-900 p-6">
            <div className="flex items-center gap-3 mb-6">
              <ImagePlus className="text-pink-400" size={22} />

              <h2 className="text-xl font-bold text-white">Parking Image</h2>
            </div>

            {parking.imageUrl && (
              <img
                src={`https://parkit-v1-production.up.railway.app${parking.imageUrl}`}
                alt="Parking"
                className="w-72 h-44 object-cover rounded-xl border border-slate-700 mb-5"
              />
            )}

            <input
              type="file"
              accept="image/*"
              className="block w-full text-slate-300 file:mr-4 file:px-4 file:py-2 file:rounded-lg file:border-0 file:bg-cyan-600 file:text-white hover:file:bg-cyan-700"
              onChange={(e) => setImageFile(e.target.files[0])}
            />

            {imageFile && (
              <p className="mt-3 text-sm text-slate-400">
                Selected: {imageFile.name}
              </p>
            )}
          </div>

          {/* Buttons */}

          <div className="flex justify-end gap-4 pb-8">
            <button
              type="button"
              onClick={() => navigate(`/parkings/${id}`)}
              className="flex items-center gap-2 rounded-xl border border-slate-700 bg-slate-900 px-6 py-3 text-slate-300 hover:bg-slate-800 transition"
            >
              <X size={18} />
              Cancel
            </button>

            <button
              type="submit"
              disabled={saving}
              className="flex items-center gap-2 rounded-xl bg-cyan-600 px-6 py-3 font-semibold text-white hover:bg-cyan-500 transition disabled:opacity-50"
            >
              <Save size={18} />

              {saving ? (
                <>
                  <div className="w-4 h-4 border-2 border-white border-t-transparent rounded-full animate-spin"></div>
                  Saving...
                </>
              ) : (
                <>
                  <Save size={18} />
                  Save Changes
                </>
              )}
            </button>
          </div>
        </div>
      </form>
    </AdminLayout>
  );
}
