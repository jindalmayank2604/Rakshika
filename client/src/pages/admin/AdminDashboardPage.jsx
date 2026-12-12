import React, { useState, useEffect } from 'react';
import {
  ShieldCheck,
  Sparkles,
  AlertTriangle,
  Users,
  BellRing,
  MessageSquare,
  MapPin,
  CheckCircle2,
  Clock,
  Activity
} from 'lucide-react';
import {
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
  PieChart,
  Pie,
  Cell
} from 'recharts';
import { GlassCard } from '../../components/ui/GlassCard';
import { Button } from '../../components/ui/Button';
import { Modal } from '../../components/ui/Modal';
import { useSafety } from '../../context/SafetyContext';
import { useAuth } from '../../context/AuthContext';
import { useNotifications } from '../../context/NotificationContext';
import { apiService } from '../../services/api';

export const AdminDashboardPage = () => {
  const { reports, reloadReports } = useSafety();
  const { isAdmin } = useAuth();
  const { showToast } = useNotifications();
  const [selectedReport, setSelectedReport] = useState(null);
  const [adminNotes, setAdminNotes] = useState('');
  const [filterTab, setFilterTab] = useState('All');
  const [actionLoading, setActionLoading] = useState(false);
  const [sosActionId, setSosActionId] = useState(null);
  const [adminData, setAdminData] = useState(null);

  const loadAdminAnalytics = async () => {
    try {
      const data = await apiService.getAdminStats();
      setAdminData(data);
    } catch (err) {
      console.warn('Admin stats fetch notice:', err.message);
    }
  };

  useEffect(() => {
    if (isAdmin) {
      loadAdminAnalytics();
    }
  }, [isAdmin]);

  const stats = adminData?.stats || {
    totalUsers: 0,
    totalReports: reports.length,
    pendingReview: reports.filter(r => ['Pending', 'Submitted', 'Under Review', 'Unresolved'].includes(r.status)).length,
    verifiedReports: reports.filter(r => r.status === 'Verified').length,
    resolvedReports: reports.filter(r => r.status === 'Resolved').length,
    totalSosAlerts: 0,
    activeSosAlerts: 0,
    totalEmergencyContacts: 0,
    totalCommunityPosts: 0,
    avgSafetyScore: 0,
    resolutionRate: '0%'
  };

  const monthlyChartData = (adminData?.monthlyTrends || []).map(m => ({
    name: m.month_key,
    reports: Number(m.total_incidents),
    resolved: Number(m.resolved_count)
  }));

  const categoryPieData = (adminData?.categoryDistribution || []).filter(c => c.count > 0);
  const totalCatCount = categoryPieData.reduce((acc, c) => acc + c.count, 0) || 1;
  const recentSosAlerts = adminData?.recentSosAlerts || [];
  const unsafeLocations = adminData?.unsafeLocations || [];
  const userActivity = adminData?.userActivity || [];

  const handleUpdateStatus = async (reportId, newStatus, newVerification) => {
    setActionLoading(true);
    try {
      await apiService.updateReportStatus(reportId, newStatus, newVerification, adminNotes);
      showToast(`Report #${reportId} updated to ${newStatus}.`, 'success');
      setSelectedReport(null);
      setAdminNotes('');
      await reloadReports();
      await loadAdminAnalytics();
    } catch (err) {
      showToast(err.message, 'error');
    } finally {
      setActionLoading(false);
    }
  };

  const handleSosStatusChange = async (alertId, nextStatus) => {
    setSosActionId(alertId);
    try {
      const res = await apiService.updateSosStatus(alertId, nextStatus);
      if (res.success) {
        showToast(`SOS Alert #${alertId} marked as ${nextStatus}.`, 'success');
        await loadAdminAnalytics();
      } else {
        showToast(res.message || 'Failed to update SOS status.', 'error');
      }
    } catch (err) {
      showToast(err.message, 'error');
    } finally {
      setSosActionId(null);
    }
  };

  const filteredReports = reports.filter((r) => {
    if (filterTab === 'Unresolved') return r.status !== 'Resolved';
    if (filterTab === 'Resolved') return r.status === 'Resolved';
    return true;
  });

  if (!isAdmin) {
    return (
      <div className="max-w-xl mx-auto py-16 text-center space-y-3">
        <AlertTriangle className="w-10 h-10 text-amber-600 mx-auto" />
        <h2 className="text-xl font-bold text-wine-plum dark:text-bone">Administrator Access Required</h2>
        <p className="text-xs text-dust-grey-dark dark:text-silver">
          Please sign in with an Administrator account (e.g., <code>admin@wesafe.org</code>) to access the WeSafe Safety Command Center.
        </p>
      </div>
    );
  }

  return (
    <div className="space-y-6 max-w-7xl mx-auto pb-16">
      {/* Header */}
      <div className="flex flex-col md:flex-row md:items-end justify-between gap-4">
        <div>
          <div className="flex items-center gap-2 mb-1">
            <span className="text-xs font-bold uppercase tracking-wider text-wine-plum dark:text-silver">
              Authority &amp; Moderation Portal
            </span>
            <span className="px-2 py-0.5 rounded-full bg-powder-petal dark:bg-wine-plum text-wine-plum dark:text-bone text-[10px] font-bold border border-dust-grey/60 dark:border-smoky-rose/30">
              Admin Role Active
            </span>
          </div>
          <h2 className="text-2xl sm:text-3xl font-extrabold text-wine-plum dark:text-bone tracking-tight">
            WeSafe Safety Command Center
          </h2>
          <p className="text-xs sm:text-sm text-dust-grey-dark dark:text-silver mt-0.5">
            Monitor live SOS alerts, review community incident submissions, track high-risk corridors, and manage user safety activity.
          </p>
        </div>

        <div className="flex items-center gap-2 text-xs font-bold text-emerald-700 dark:text-emerald-400 glass-card px-3.5 py-2 rounded-xl border border-dust-grey/60 dark:border-smoky-rose/30">
          <Activity className="w-4 h-4" />
          <span>Resolution Rate: {stats.resolutionRate}</span>
        </div>
      </div>

      {/* 1. Primary Overview Metric Cards */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <GlassCard className="p-5 space-y-1 border border-dust-grey/60 dark:border-smoky-rose/30 shadow-warm-sm">
          <span className="text-xs font-bold text-dust-grey-dark dark:text-silver uppercase tracking-wider">Total Reports</span>
          <div className="text-3xl font-black text-wine-plum dark:text-bone">{stats.totalReports}</div>
          <p className="text-[11px] text-emerald-700 dark:text-emerald-400 font-semibold">Active across Tricity &amp; Patiala</p>
        </GlassCard>

        <GlassCard className="p-5 space-y-1 border-amber-300/60 dark:border-amber-700/40 bg-amber-50/50 dark:bg-amber-950/30">
          <span className="text-xs font-bold text-amber-800 dark:text-amber-300 uppercase tracking-wider">Pending / Unresolved</span>
          <div className="text-3xl font-black text-amber-900 dark:text-amber-200">{stats.pendingReview}</div>
          <p className="text-[11px] text-amber-700 dark:text-amber-400 font-semibold">Requires verification</p>
        </GlassCard>

        <GlassCard className="p-5 space-y-1 border-wine-plum/40 dark:border-smoky-rose/40 bg-powder-petal/50 dark:bg-wine-plum/40">
          <span className="text-xs font-bold text-wine-plum dark:text-silver uppercase tracking-wider">Verified Hazards</span>
          <div className="text-3xl font-black text-wine-plum dark:text-bone">{stats.verifiedReports}</div>
          <p className="text-[11px] text-wine-plum dark:text-silver font-semibold">Broadcast to safe map</p>
        </GlassCard>

        <GlassCard className="p-5 space-y-1 border-emerald-300/60 dark:border-emerald-700/40 bg-emerald-50/50 dark:bg-emerald-950/30">
          <span className="text-xs font-bold text-emerald-800 dark:text-emerald-300 uppercase tracking-wider">Resolved</span>
          <div className="text-3xl font-black text-emerald-900 dark:text-emerald-200">{stats.resolvedReports}</div>
          <p className="text-[11px] text-emerald-700 dark:text-emerald-400 font-semibold">Fix completed</p>
        </GlassCard>
      </div>

      {/* 1b. Secondary Platform Telemetry Row */}
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <GlassCard className="p-4 flex items-center gap-3 border border-dust-grey/60 dark:border-smoky-rose/30">
          <Users className="w-5 h-5 text-wine-plum dark:text-bone" />
          <div>
            <div className="text-lg font-black text-wine-plum dark:text-bone">{stats.totalUsers}</div>
            <div className="text-[11px] text-dust-grey-dark dark:text-silver">Registered Users</div>
          </div>
        </GlassCard>
        <GlassCard className="p-4 flex items-center gap-3 border border-dust-grey/60 dark:border-smoky-rose/30">
          <BellRing className="w-5 h-5 text-rose-600" />
          <div>
            <div className="text-lg font-black text-wine-plum dark:text-bone">
              {stats.totalSosAlerts}{' '}
              {stats.activeSosAlerts > 0 && (
                <span className="text-xs font-bold text-rose-600">({stats.activeSosAlerts} active)</span>
              )}
            </div>
            <div className="text-[11px] text-dust-grey-dark dark:text-silver">Total SOS Alerts</div>
          </div>
        </GlassCard>
        <GlassCard className="p-4 flex items-center gap-3 border border-dust-grey/60 dark:border-smoky-rose/30">
          <MessageSquare className="w-5 h-5 text-accent" />
          <div>
            <div className="text-lg font-black text-wine-plum dark:text-bone">{stats.totalCommunityPosts}</div>
            <div className="text-[11px] text-dust-grey-dark dark:text-silver">Community Posts</div>
          </div>
        </GlassCard>
        <GlassCard className="p-4 flex items-center gap-3 border border-dust-grey/60 dark:border-smoky-rose/30">
          <MapPin className="w-5 h-5 text-emerald-600" />
          <div>
            <div className="text-lg font-black text-wine-plum dark:text-bone">{stats.avgSafetyScore} / 5</div>
            <div className="text-[11px] text-dust-grey-dark dark:text-silver">Avg Location Rating</div>
          </div>
        </GlassCard>
      </div>

      {/* 2. Analytics Charts */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        <div className="lg:col-span-8">
          <GlassCard className="p-6 space-y-4 border border-dust-grey/60 dark:border-smoky-rose/30 shadow-warm-sm">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-bold text-wine-plum dark:text-bone">Monthly Incident vs Resolution Trends</h3>
              <span className="px-2 py-0.5 rounded-full bg-powder-petal/70 dark:bg-wine-plum text-[10px] font-bold text-wine-plum dark:text-bone">
                Live Telemetry
              </span>
            </div>
            <div className="w-full h-64">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={monthlyChartData}>
                  <CartesianGrid strokeDasharray="3 3" vertical={false} stroke="#d6ccc2" opacity={0.4} />
                  <XAxis dataKey="name" stroke="#6d2e46" fontSize={12} />
                  <YAxis stroke="#6d2e46" fontSize={12} />
                  <Tooltip
                    contentStyle={{
                      backgroundColor: 'rgba(245, 235, 224, 0.95)',
                      borderRadius: '12px',
                      border: '1px solid #d6ccc2',
                      color: '#6d2e46'
                    }}
                  />
                  <Bar dataKey="reports" fill="#6d2e46" radius={[6, 6, 0, 0]} name="Reports Filed" />
                  <Bar dataKey="resolved" fill="#a26769" radius={[6, 6, 0, 0]} name="Resolved" />
                </BarChart>
              </ResponsiveContainer>
            </div>
          </GlassCard>
        </div>

        <div className="lg:col-span-4">
          <GlassCard className="p-6 space-y-4 border border-dust-grey/60 dark:border-smoky-rose/30 shadow-warm-sm">
            <h3 className="text-base font-bold text-wine-plum dark:text-bone">Incident Distribution</h3>
            <div className="w-full h-48">
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie
                    data={categoryPieData}
                    cx="50%"
                    cy="50%"
                    innerRadius={45}
                    outerRadius={70}
                    paddingAngle={4}
                    dataKey="count"
                  >
                    {categoryPieData.map((entry, index) => (
                      <Cell key={`cell-${index}`} fill={entry.color} />
                    ))}
                  </Pie>
                  <Tooltip />
                </PieChart>
              </ResponsiveContainer>
            </div>
            <div className="space-y-1.5 pt-2 border-t border-dust-grey/40 dark:border-smoky-rose/20 max-h-40 overflow-y-auto">
              {categoryPieData.map((c) => (
                <div key={c.name} className="flex items-center justify-between text-xs">
                  <div className="flex items-center gap-2">
                    <span className="w-2.5 h-2.5 rounded-full" style={{ backgroundColor: c.color }} />
                    <span className="text-wine-plum dark:text-bone font-medium">{c.name}</span>
                  </div>
                  <span className="font-bold text-wine-plum dark:text-bone">
                    {c.count} ({Math.round((c.count / totalCatCount) * 100)}%)
                  </span>
                </div>
              ))}
            </div>
          </GlassCard>
        </div>
      </div>

      {/* 3. SOS Monitoring & Safety Location Hotspots */}
      <div className="grid grid-cols-1 lg:grid-cols-12 gap-6">
        {/* Emergency SOS Alert History */}
        <div className="lg:col-span-7">
          <GlassCard className="p-6 space-y-4 border border-dust-grey/60 dark:border-smoky-rose/30 shadow-warm-sm">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <BellRing className="w-4 h-4 text-rose-600" />
                <h3 className="text-base font-bold text-wine-plum dark:text-bone">Emergency SOS Monitoring</h3>
              </div>
              <span className="text-[11px] font-bold text-dust-grey-dark dark:text-silver">
                Latest {recentSosAlerts.length} alerts
              </span>
            </div>

            <div className="space-y-2.5 max-h-80 overflow-y-auto pr-1">
              {recentSosAlerts.map((sos) => (
                <div
                  key={sos.alert_id}
                  className="p-3.5 rounded-2xl border border-dust-grey/50 dark:border-smoky-rose/30 bg-parchment/60 dark:bg-wine-plum/40 flex flex-col sm:flex-row sm:items-center justify-between gap-3"
                >
                  <div className="space-y-0.5">
                    <div className="flex items-center gap-2">
                      <span className="text-xs font-bold text-wine-plum dark:text-bone">{sos.user_name}</span>
                      <span className={`text-[10px] font-bold px-2 py-0.5 rounded-full ${
                        sos.alert_status === 'Active'
                          ? 'bg-rose-100 text-rose-800 dark:bg-rose-950 dark:text-rose-300'
                          : sos.alert_status === 'Acknowledged'
                          ? 'bg-amber-100 text-amber-800 dark:bg-amber-950 dark:text-amber-300'
                          : 'bg-emerald-100 text-emerald-800 dark:bg-emerald-950 dark:text-emerald-300'
                      }`}>
                        {sos.alert_status}
                      </span>
                      <span className="text-[10px] text-dust-grey-dark dark:text-silver">{sos.trigger_method}</span>
                    </div>
                    <p className="text-xs text-wine-plum/80 dark:text-silver">{sos.address || sos.message}</p>
                    <p className="text-[10px] text-dust-grey-dark dark:text-silver flex items-center gap-1">
                      <Clock className="w-3 h-3" />
                      {sos.triggered_at ? new Date(sos.triggered_at).toLocaleString() : ''} • {sos.user_phone}
                    </p>
                  </div>

                  {sos.alert_status !== 'Resolved' && sos.alert_status !== 'Cancelled' && (
                    <div className="flex items-center gap-1.5 flex-shrink-0">
                      {sos.alert_status === 'Active' && (
                        <Button
                          variant="outline"
                          size="sm"
                          loading={sosActionId === sos.alert_id}
                          onClick={() => handleSosStatusChange(sos.alert_id, 'Acknowledged')}
                        >
                          Acknowledge
                        </Button>
                      )}
                      <Button
                        variant="primary"
                        size="sm"
                        loading={sosActionId === sos.alert_id}
                        onClick={() => handleSosStatusChange(sos.alert_id, 'Resolved')}
                      >
                        Resolve
                      </Button>
                    </div>
                  )}
                </div>
              ))}
            </div>
          </GlassCard>
        </div>

        {/* High-Incident Safety Locations & User Activity */}
        <div className="lg:col-span-5 space-y-6">
          <GlassCard className="p-6 space-y-3 border border-dust-grey/60 dark:border-smoky-rose/30 shadow-warm-sm">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <MapPin className="w-4 h-4 text-wine-plum dark:text-bone" />
                <h3 className="text-base font-bold text-wine-plum dark:text-bone">Safety Location Monitoring</h3>
              </div>
              <span className="text-[11px] font-bold text-dust-grey-dark dark:text-silver">Top Hotspots</span>
            </div>

            <div className="space-y-2 max-h-56 overflow-y-auto pr-1">
              {unsafeLocations.map((loc) => (
                <div
                  key={loc.location_id}
                  className="p-3 rounded-xl border border-dust-grey/50 dark:border-smoky-rose/30 flex items-center justify-between gap-2 text-xs"
                >
                  <div className="min-w-0">
                    <div className="font-bold text-wine-plum dark:text-bone truncate">{loc.location_name}</div>
                    <div className="text-[11px] text-dust-grey-dark dark:text-silver">
                      {loc.city} • {loc.location_type} • Avg Rating {loc.avg_user_rating}/5
                    </div>
                  </div>
                  <div className="text-right flex-shrink-0">
                    <div className="font-black text-rose-700 dark:text-rose-400">{loc.unresolved_incidents} active</div>
                    <div className="text-[10px] text-dust-grey-dark dark:text-silver">{loc.total_incidents} total</div>
                  </div>
                </div>
              ))}
            </div>
          </GlassCard>

          <GlassCard className="p-6 space-y-3 border border-dust-grey/60 dark:border-smoky-rose/30 shadow-warm-sm">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Users className="w-4 h-4 text-wine-plum dark:text-bone" />
                <h3 className="text-base font-bold text-wine-plum dark:text-bone">Top Community Contributors</h3>
              </div>
              <span className="text-[11px] font-bold text-dust-grey-dark dark:text-silver">User Activity</span>
            </div>

            <div className="space-y-2 max-h-52 overflow-y-auto pr-1">
              {userActivity.slice(0, 6).map((u) => (
                <div
                  key={u.user_id}
                  className="p-2.5 rounded-xl border border-dust-grey/40 dark:border-smoky-rose/20 flex items-center justify-between text-xs"
                >
                  <div className="min-w-0">
                    <div className="font-bold text-wine-plum dark:text-bone truncate">{u.name}</div>
                    <div className="text-[10px] text-dust-grey-dark dark:text-silver">{u.home_city || 'Tricity'} • {u.role}</div>
                  </div>
                  <div className="flex items-center gap-2 text-[11px] font-semibold text-wine-plum dark:text-silver flex-shrink-0">
                    <span>{u.reports_count} reports</span>
                    <span>•</span>
                    <span>{u.sos_count} SOS</span>
                  </div>
                </div>
              ))}
            </div>
          </GlassCard>
        </div>
      </div>

      {/* 4. Moderation & Verification Queue */}
      <div className="space-y-4">
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
          <h3 className="text-lg font-bold text-wine-plum dark:text-bone">Report Review &amp; Verification Queue</h3>
          <div className="flex items-center gap-1.5">
            {['All', 'Unresolved', 'Resolved'].map((tab) => (
              <button
                key={tab}
                onClick={() => setFilterTab(tab)}
                className={`px-3 py-1.5 rounded-xl text-xs font-bold transition-colors ${
                  filterTab === tab
                    ? 'bg-wine-plum text-bone dark:bg-bone dark:text-wine-plum shadow-sm'
                    : 'glass-card text-wine-plum dark:text-bone hover:bg-powder-petal/50 border border-dust-grey/60 dark:border-smoky-rose/30'
                }`}
              >
                {tab}
              </button>
            ))}
          </div>
        </div>

        <div className="space-y-3">
          {filteredReports.map((report) => (
            <GlassCard key={report.id} className="p-5 flex flex-col md:flex-row md:items-center justify-between gap-4 border border-dust-grey/60 dark:border-smoky-rose/30 shadow-warm-sm">
              <div className="flex items-start gap-4">
                {report.image_url ? (
                  <img
                    src={report.image_url}
                    alt={report.title}
                    className="w-16 h-16 rounded-2xl object-cover border border-dust-grey/60 flex-shrink-0"
                  />
                ) : (
                  <div className="w-16 h-16 rounded-2xl bg-powder-petal/60 dark:bg-wine-plum flex items-center justify-center border border-dust-grey/60 flex-shrink-0">
                    <MapPin className="w-6 h-6 text-wine-plum dark:text-bone" />
                  </div>
                )}
                <div className="space-y-1">
                  <div className="flex flex-wrap items-center gap-2">
                    <span className="text-xs font-bold uppercase tracking-wider text-accent dark:text-almond-dark">{report.category}</span>
                    <span className={`text-[10px] font-bold px-2 py-0.5 rounded-full ${
                      report.severity === 'Critical' || report.severity === 'High'
                        ? 'bg-rose-100 text-rose-800 dark:bg-rose-950 dark:text-rose-300'
                        : 'bg-amber-100 text-amber-800 dark:bg-amber-950 dark:text-amber-300'
                    }`}>
                      {report.severity}
                    </span>
                    <span className="text-[10px] font-bold px-2 py-0.5 rounded-full bg-powder-petal dark:bg-wine-plum text-wine-plum dark:text-bone border border-dust-grey/50">
                      {report.status}
                    </span>
                  </div>
                  <h4 className="text-sm font-bold text-wine-plum dark:text-bone">{report.title}</h4>
                  <p className="text-xs text-dust-grey-dark dark:text-silver line-clamp-1">{report.description}</p>
                  <p className="text-[11px] text-dust-grey-dark dark:text-silver">
                    📍 {report.address} • {report.city || 'Tricity'} • {report.created_at ? new Date(report.created_at).toLocaleDateString() : ''}
                  </p>
                </div>
              </div>

              <div className="flex items-center gap-2 self-end md:self-center">
                <Button variant="primary" size="sm" onClick={() => setSelectedReport(report)}>
                  Review Details
                </Button>
              </div>
            </GlassCard>
          ))}
        </div>
      </div>

      {/* Review Modal */}
      {selectedReport && (
        <Modal
          isOpen={Boolean(selectedReport)}
          onClose={() => setSelectedReport(null)}
          maxWidth="max-w-2xl"
          title={`Review Report #${selectedReport.id}`}
        >
          <div className="space-y-4">
            <div className="flex items-center gap-2">
              <span className="text-xs font-bold px-2.5 py-1 rounded-lg bg-powder-petal text-wine-plum dark:bg-wine-plum dark:text-bone">{selectedReport.category}</span>
              <span className="text-xs font-bold px-2.5 py-1 rounded-lg bg-rose-100 text-rose-800 dark:bg-rose-950 dark:text-rose-300">{selectedReport.severity} Severity</span>
              <span className="text-xs font-bold px-2.5 py-1 rounded-lg bg-emerald-100 text-emerald-800 dark:bg-emerald-950 dark:text-emerald-300">{selectedReport.status}</span>
            </div>

            <h3 className="text-lg font-bold text-wine-plum dark:text-bone">{selectedReport.title}</h3>
            <p className="text-xs text-wine-plum/90 dark:text-silver glass-card p-3.5 rounded-2xl border border-dust-grey/60 dark:border-smoky-rose/30">
              {selectedReport.description}
            </p>

            <div className="p-3.5 bg-powder-petal/60 dark:bg-wine-plum/60 rounded-2xl border border-dust-grey/60 dark:border-smoky-rose/30 space-y-1">
              <div className="flex items-center gap-1.5 text-xs font-bold text-wine-plum dark:text-bone">
                <Sparkles className="w-3.5 h-3.5 text-accent" />
                <span>WeSafe AI Suggested Assessment (Gemini)</span>
              </div>
              <p className="text-xs text-wine-plum/90 dark:text-silver">
                {selectedReport.ai_summary || 'Analyzed as medium priority municipal maintenance issue.'}
              </p>
            </div>

            <div className="space-y-1.5">
              <label className="block text-xs font-bold text-wine-plum dark:text-silver uppercase">
                Administrative / Audit Notes:
              </label>
              <textarea
                rows={2}
                placeholder="e.g. Verified with sector police outpost / Forwarded to municipal lighting cell..."
                value={adminNotes}
                onChange={(e) => setAdminNotes(e.target.value)}
                className="w-full text-xs p-3 rounded-xl glass-input"
              />
            </div>

            <div className="pt-3 border-t border-dust-grey/40 dark:border-smoky-rose/20 flex flex-wrap items-center justify-between gap-2">
              <div className="flex gap-2">
                <Button
                  variant="primary"
                  size="sm"
                  loading={actionLoading}
                  onClick={() => handleUpdateStatus(selectedReport.id, 'Verified', 'Community Verified')}
                >
                  <CheckCircle2 className="w-3.5 h-3.5 mr-1" />
                  Verify Report
                </Button>
                <Button
                  variant="primary"
                  size="sm"
                  loading={actionLoading}
                  onClick={() => handleUpdateStatus(selectedReport.id, 'Resolved', 'Authority Verified')}
                >
                  Mark Resolved
                </Button>
              </div>

              <Button
                variant="outline"
                size="sm"
                loading={actionLoading}
                onClick={() => handleUpdateStatus(selectedReport.id, 'Rejected', 'Flagged')}
              >
                Flag / Reject
              </Button>
            </div>
          </div>
        </Modal>
      )}
    </div>
  );
};
