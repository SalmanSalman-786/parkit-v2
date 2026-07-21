import { useEffect, useState } from "react";
import {
  Megaphone,
  Plus,
  Trash2,
  Power,
  PowerOff,
} from "lucide-react";

import AdminLayout from "../layouts/AdminLayout";
import Modal from "../components/ui/Modal";
import api from "../services/api";

export default function Announcements() {
  const [announcements, setAnnouncements] = useState([]);
  const [loading, setLoading] = useState(true);

  const [showModal, setShowModal] = useState(false);

  const [title, setTitle] = useState("");
  const [message, setMessage] = useState("");

  const [publishing, setPublishing] = useState(false);

  useEffect(() => {
    loadAnnouncements();
  }, []);

    const loadAnnouncements = async () => {
    try {
      setLoading(true);

      const res = await api.get("/admin/announcements");

      setAnnouncements(res.data);
    } catch (err) {
      console.error("Failed to load announcements", err);
    } finally {
      setLoading(false);
    }
  };

  const createAnnouncement = async () => {
    if (!title.trim() || !message.trim()) return;

    try {
      setPublishing(true);

      await api.post("/admin/announcements", {
        title,
        message,
      });

      setTitle("");
      setMessage("");

      setShowModal(false);

      loadAnnouncements();
    } catch (err) {
      console.error("Failed to publish announcement", err);
    } finally {
      setPublishing(false);
    }
  };

  const toggleAnnouncement = async (announcement) => {
    try {
      if (announcement.active) {
        await api.put(
          `/admin/announcements/${announcement.id}/disable`
        );
      } else {
        await api.put(
          `/admin/announcements/${announcement.id}/enable`
        );
      }

      loadAnnouncements();
    } catch (err) {
      console.error("Failed to update announcement", err);
    }
  };

  const deleteAnnouncement = async (id) => {
    if (!window.confirm("Delete this announcement?")) return;

    try {
      await api.delete(`/admin/announcements/${id}`);

      loadAnnouncements();
    } catch (err) {
      console.error("Failed to delete announcement", err);
    }
  };

    return (
    <AdminLayout>
      <div className="space-y-6">

        {/* Header */}
        <div className="flex items-center justify-between">

          <div>
            <div className="flex items-center gap-3">
              <div className="p-3 rounded-xl bg-blue-500/10 border border-blue-500/20">
                <Megaphone className="w-6 h-6 text-cyan-400" />
              </div>

              <div>
                <h1 className="text-2xl font-bold text-white">
                  Announcements
                </h1>

                <p className="text-sm text-slate-400 mt-1">
                  Broadcast important updates to all users.
                </p>
              </div>
            </div>
          </div>

          <button
            onClick={() => setShowModal(true)}
            className="
              flex items-center gap-2
              px-5 py-3
              rounded-xl
              bg-gradient-to-r
              from-blue-600
              to-indigo-600
              hover:from-blue-500
              hover:to-indigo-500
              text-white
              font-semibold
              transition-all
              duration-200
              shadow-lg
              shadow-blue-500/20
              cursor-pointer
            "
          >
            <Plus size={18} />
            New Announcement
          </button>

        </div>

        {/* Body */}

        <div className="rounded-2xl border border-slate-800 bg-slate-900 overflow-hidden">

          {loading ? (

            <div className="p-10 text-center text-slate-400">
              Loading announcements...
            </div>

          ) : announcements.length === 0 ? (

            <div className="flex flex-col items-center justify-center py-20">

              <Megaphone
                size={50}
                className="text-slate-600 mb-5"
              />

              <h2 className="text-lg font-semibold text-white">
                No Announcements
              </h2>

              <p className="text-slate-500 mt-2">
                Create your first announcement.
              </p>

            </div>

          ) : (

            <div className="divide-y divide-slate-800">

              {/* Cards will come here */}

            </div>

          )}

        </div>

      </div>
      {announcements.map((announcement) => (
  <div
    key={announcement.id}
    className="p-6 hover:bg-slate-800/40 transition-colors duration-200"
  >
    <div className="flex items-start justify-between gap-5">

      {/* Left */}
      <div className="flex-1">

        <div className="flex items-center gap-3">

          <Megaphone className="w-5 h-5 text-cyan-400" />

          <h3 className="text-lg font-semibold text-white">
            {announcement.title}
          </h3>

          <span
            className={`px-3 py-1 rounded-full text-xs font-semibold ${
              announcement.active
                ? "bg-green-500/10 text-green-400 border border-green-500/20"
                : "bg-red-500/10 text-red-400 border border-red-500/20"
            }`}
          >
            {announcement.active ? "ACTIVE" : "DISABLED"}
          </span>

        </div>

        <p className="mt-3 text-sm leading-7 text-slate-400">
          {announcement.message}
        </p>

        <div className="mt-4 text-xs text-slate-500">
          {new Date(announcement.createdAt).toLocaleString("en-IN")}
        </div>

      </div>

      {/* Right */}
      <div className="flex items-center gap-2">

        <button
          onClick={() => toggleAnnouncement(announcement)}
          className={`flex items-center gap-2 px-4 py-2 rounded-xl text-sm font-medium transition-all ${
            announcement.active
              ? "bg-amber-500/10 text-amber-400 hover:bg-amber-500/20"
              : "bg-green-500/10 text-green-400 hover:bg-green-500/20"
          }`}
        >
          {announcement.active ? (
            <>
              <PowerOff size={16} />
              Disable
            </>
          ) : (
            <>
              <Power size={16} />
              Enable
            </>
          )}
        </button>

        <button
          onClick={() => deleteAnnouncement(announcement.id)}
          className="flex items-center gap-2 px-4 py-2 rounded-xl bg-red-500/10 text-red-400 hover:bg-red-500/20 transition-all"
        >
          <Trash2 size={16} />
          Delete
        </button>

      </div>

    </div>
  </div>
))}
      <Modal
        isOpen={showModal}
        onClose={() => {
          setShowModal(false);
          setTitle("");
          setMessage("");
        }}
        title="New Announcement"
      >
        <div className="space-y-5">

          <div>
            <label className="block text-sm font-medium text-slate-300 mb-2">
              Title
            </label>

            <input
              type="text"
              value={title}
              onChange={(e) => setTitle(e.target.value)}
              placeholder="Enter announcement title"
              className="
                w-full
                rounded-xl
                border
                border-slate-700
                bg-slate-800
                px-4
                py-3
                text-white
                placeholder:text-slate-500
                focus:border-cyan-500
                focus:outline-none
              "
            />
          </div>

          <div>
            <label className="block text-sm font-medium text-slate-300 mb-2">
              Message
            </label>

            <textarea
              rows={5}
              value={message}
              onChange={(e) => setMessage(e.target.value)}
              placeholder="Enter announcement message"
              className="
                w-full
                rounded-xl
                border
                border-slate-700
                bg-slate-800
                px-4
                py-3
                text-white
                placeholder:text-slate-500
                resize-none
                focus:border-cyan-500
                focus:outline-none
              "
            />
          </div>

          <div className="flex justify-end gap-3 pt-2">

            <button
              onClick={() => {
                setShowModal(false);
                setTitle("");
                setMessage("");
              }}
              className="
                px-5
                py-2.5
                rounded-xl
                border
                border-slate-700
                text-slate-300
                hover:bg-slate-800
                transition
              "
            >
              Cancel
            </button>

            <button
              onClick={createAnnouncement}
              disabled={publishing}
              className="
                px-6
                py-2.5
                rounded-xl
                bg-gradient-to-r
                from-blue-600
                to-indigo-600
                hover:from-blue-500
                hover:to-indigo-500
                disabled:opacity-50
                text-white
                font-semibold
                transition
              "
            >
              {publishing ? "Publishing..." : "Publish"}
            </button>

          </div>

        </div>
      </Modal>
    </AdminLayout>
  );
}