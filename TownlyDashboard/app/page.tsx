'use client';

import { useCallback, useEffect, useMemo, useState } from 'react';
import {
  AlertCircle,
  CheckCircle2,
  Clock,
  Database,
  Filter,
  Loader2,
  MapPin,
  MoreHorizontal,
  Plus,
  RefreshCw,
  Settings,
  ShieldAlert,
  TrendingUp,
} from 'lucide-react';
import {
  Bar,
  BarChart,
  CartesianGrid,
  Cell,
  Pie,
  PieChart,
  ResponsiveContainer,
  Tooltip as RechartsTooltip,
  XAxis,
  YAxis,
} from 'recharts';

import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from '@/components/ui/dialog';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Textarea } from '@/components/ui/textarea';
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';
import {
  Tooltip,
  TooltipContent,
  TooltipProvider,
  TooltipTrigger,
} from '@/components/ui/tooltip';
import { Report, getSupabase, resetSupabaseClient } from '@/lib/supabase-client';
import {
  SupabaseConfig,
  getConfig,
  saveConfig,
} from '@/lib/supabase-config';

type LoadState = 'idle' | 'loading' | 'success' | 'error';

const CATEGORY_COLORS: Record<string, string> = {
  Infrastructure: '#3b82f6',
  Safety: '#ef4444',
  Environment: '#10b981',
  'Public Services': '#f59e0b',
  Noise: '#8b5cf6',
  Parking: '#06b6d4',
  Sanitation: '#84cc16',
  Animals: '#ec4899',
  Lighting: '#f97316',
  Other: '#6b7280',
};

function getColorForCategory(name: string): string {
  if (CATEGORY_COLORS[name]) return CATEGORY_COLORS[name];
  const hash = name.split('').reduce((acc, c) => acc + c.charCodeAt(0), 0);
  const palette = ['#3b82f6', '#ef4444', '#10b981', '#f59e0b', '#8b5cf6', '#06b6d4', '#84cc16', '#ec4899', '#f97316', '#6b7280'];
  return palette[hash % palette.length];
}

function formatRelativeTime(dateStr: string): string {
  const date = new Date(dateStr);
  const now = new Date();
  const diffMs = now.getTime() - date.getTime();
  const diffHours = Math.floor(diffMs / (1000 * 60 * 60));
  const diffDays = Math.floor(diffHours / 24);

  if (diffDays > 0) return `${diffDays}d ago`;
  if (diffHours > 0) return `${diffHours}h ago`;
  const diffMins = Math.floor(diffMs / (1000 * 60));
  if (diffMins > 0) return `${diffMins}m ago`;
  return 'just now';
}

export default function DashboardPage() {
  const [reports, setReports] = useState<Report[]>([]);
  const [allReports, setAllReports] = useState<Report[]>([]);
  const [loadState, setLoadState] = useState<LoadState>('idle');
  const [errorMsg, setErrorMsg] = useState('');
  const [config, setConfig] = useState<SupabaseConfig | null>(null);
  const [settingsOpen, setSettingsOpen] = useState(false);
  const [settingsForm, setSettingsForm] = useState<SupabaseConfig>({
    url: '',
    anonKey: '',
  });
  const [categoryFilter, setCategoryFilter] = useState<string>('all');
  const [search, setSearch] = useState('');
  const [updatingId, setUpdatingId] = useState<string | null>(null);
  const [addOpen, setAddOpen] = useState(false);
  const [newReport, setNewReport] = useState({
    name: '',
    description: '',
    location: '',
  });
  const [addError, setAddError] = useState('');
  const [adding, setAdding] = useState(false);

  const loadReports = useCallback(async () => {
    const currentConfig = getConfig();
    if (!currentConfig.url || !currentConfig.anonKey) {
      setLoadState('error');
      setErrorMsg(
        'Supabase is not configured. Click the settings icon to add your URL and API key.'
      );
      return;
    }

    setLoadState('loading');
    setErrorMsg('');
    try {
      const supabase = getSupabase();
      const { data, error } = await supabase
        .from('Reports')
        .select('*')
        .order('created_at', { ascending: false });

      if (error) throw error;

      const rows = (data || []) as Report[];
      setAllReports(rows);
      setReports(rows.filter((r) => !r.is_resolved));
      setLoadState('success');
    } catch (err) {
      setLoadState('error');
      setErrorMsg(
        err instanceof Error
          ? err.message
          : 'Failed to load reports. Check your Supabase settings.'
      );
    }
  }, []);

  useEffect(() => {
    const stored = getConfig();
    setConfig(stored);
    setSettingsForm(stored);
    loadReports();
  }, [loadReports]);

  const handleSaveSettings = () => {
    saveConfig(settingsForm);
    setConfig(settingsForm);
    resetSupabaseClient();
    setSettingsOpen(false);
    loadReports();
  };

  const toggleResolved = async (id: string, currentlyResolved: boolean) => {
    setUpdatingId(id);
    try {
      const supabase = getSupabase();
      const { error } = await supabase
        .from('Reports')
        .update({ is_resolved: !currentlyResolved })
        .eq('id', id);
      if (error) throw error;

      const updated = !currentlyResolved;
      setAllReports((prev) =>
        prev.map((r) => (r.id === id ? { ...r, is_resolved: updated } : r))
      );
      setReports((prev) =>
        updated
          ? prev.filter((r) => r.id !== id)
          : prev.map((r) => (r.id === id ? { ...r, is_resolved: false } : r))
      );
    } catch (err) {
      setErrorMsg(
        err instanceof Error ? err.message : 'Failed to update report.'
      );
    } finally {
      setUpdatingId(null);
    }
  };

  const deleteReport = async (id: string) => {
    setUpdatingId(id);
    try {
      const supabase = getSupabase();
      const { error } = await supabase.from('Reports').delete().eq('id', id);
      if (error) throw error;

      setAllReports((prev) => prev.filter((r) => r.id !== id));
      setReports((prev) => prev.filter((r) => r.id !== id));
    } catch (err) {
      setErrorMsg(
        err instanceof Error ? err.message : 'Failed to delete report.'
      );
    } finally {
      setUpdatingId(null);
    }
  };

  const handleAddReport = async () => {
    if (!newReport.name.trim()) {
      setAddError('Name is required');
      return;
    }
    setAdding(true);
    setAddError('');
    try {
      const supabase = getSupabase();
      const { data, error } = await supabase
        .from('Reports')
        .insert({
          name: newReport.name.trim(),
          description: newReport.description.trim() || null,
          location: newReport.location.trim() || null,
          is_resolved: false,
        })
        .select()
        .single();

      if (error) throw error;

      const created = data as Report;
      setAllReports((prev) => [created, ...prev]);
      setReports((prev) => [created, ...prev]);
      setNewReport({ name: '', description: '', location: '' });
      setAddOpen(false);
    } catch (err) {
      setAddError(
        err instanceof Error
          ? err.message
          : 'Failed to add report. Your database may not allow inserts with this key.'
      );
    } finally {
      setAdding(false);
    }
  };

  // Derived statistics
  const stats = useMemo(() => {
    const openCount = allReports.filter((r) => !r.is_resolved).length;
    const resolvedCount = allReports.filter((r) => r.is_resolved).length;

    const categoryData: Record<string, number> = {};
    allReports.filter((r) => !r.is_resolved).forEach((r) => {
      categoryData[r.name] = (categoryData[r.name] || 0) + 1;
    });
    const categoryChartData = Object.entries(categoryData)
      .map(([name, value]) => ({
        name,
        value,
        fill: getColorForCategory(name),
      }))
      .sort((a, b) => b.value - a.value);

    const locationData: Record<string, number> = {};
    allReports.filter((r) => !r.is_resolved).forEach((r) => {
      const loc = r.location || 'Unknown';
      locationData[loc] = (locationData[loc] || 0) + 1;
    });
    const locationChartData = Object.entries(locationData)
      .map(([name, value]) => ({ name, value }))
      .sort((a, b) => b.value - a.value)
      .slice(0, 8);

    return {
      openCount,
      resolvedCount,
      categoryChartData,
      locationChartData,
      total: allReports.length,
    };
  }, [allReports]);

  const filteredReports = useMemo(() => {
    return reports
      .filter(
        (r) => categoryFilter === 'all' || r.name === categoryFilter
      )
      .filter(
        (r) =>
          search === '' ||
          r.name.toLowerCase().includes(search.toLowerCase()) ||
          (r.description || '').toLowerCase().includes(search.toLowerCase()) ||
          (r.location || '').toLowerCase().includes(search.toLowerCase())
      );
  }, [reports, categoryFilter, search]);

  const categories = useMemo(() => {
    const set = new Set(allReports.map((r) => r.name));
    return Array.from(set).sort();
  }, [allReports]);

  const isConfigured = Boolean(config?.url && config?.anonKey);

  return (
    <div className="min-h-screen bg-gradient-to-br from-slate-50 via-white to-slate-100 dark:from-slate-950 dark:via-slate-900 dark:to-slate-950">
      {/* Header */}
      <header className="sticky top-0 z-40 border-b border-slate-200 bg-white/80 backdrop-blur-lg dark:border-slate-800 dark:bg-slate-950/80">
        <div className="mx-auto flex max-w-7xl items-center justify-between px-6 py-4">
          <div className="flex items-center gap-3">
            <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-gradient-to-br from-blue-600 to-blue-700 text-white shadow-lg shadow-blue-600/20">
              <ShieldAlert className="h-5 w-5" />
            </div>
            <div>
              <h1 className="text-xl font-bold tracking-tight text-slate-900 dark:text-white">
                Townly Dashboard
              </h1>
              <p className="text-xs text-slate-500 dark:text-slate-400">
                Open reports overview and action panel
              </p>
            </div>
          </div>
          <div className="flex items-center gap-2">
            <Dialog open={addOpen} onOpenChange={setAddOpen}>
              <DialogTrigger asChild>
                <Button size="sm" className="gap-1.5">
                  <Plus className="h-4 w-4" />
                  New Report
                </Button>
              </DialogTrigger>
              <DialogContent className="sm:max-w-md">
                <DialogHeader>
                  <DialogTitle>New Report</DialogTitle>
                  <DialogDescription>
                    Add a new report to the database.
                  </DialogDescription>
                </DialogHeader>
                <div className="space-y-4 py-4">
                  <div className="space-y-2">
                    <Label htmlFor="report-name">Name (Category)</Label>
                    <Input
                      id="report-name"
                      placeholder="e.g. Pothole, Noise Complaint"
                      value={newReport.name}
                      onChange={(e) =>
                        setNewReport((prev) => ({
                          ...prev,
                          name: e.target.value,
                        }))
                      }
                    />
                  </div>
                  <div className="space-y-2">
                    <Label htmlFor="report-desc">Description</Label>
                    <Textarea
                      id="report-desc"
                      placeholder="Describe the issue..."
                      value={newReport.description}
                      onChange={(e) =>
                        setNewReport((prev) => ({
                          ...prev,
                          description: e.target.value,
                        }))
                      }
                    />
                  </div>
                  <div className="space-y-2">
                    <Label htmlFor="report-loc">Location</Label>
                    <Input
                      id="report-loc"
                      placeholder="e.g. Downtown, Westside"
                      value={newReport.location}
                      onChange={(e) =>
                        setNewReport((prev) => ({
                          ...prev,
                          location: e.target.value,
                        }))
                      }
                    />
                  </div>
                  {addError && (
                    <p className="text-sm text-red-600 dark:text-red-400">
                      {addError}
                    </p>
                  )}
                </div>
                <DialogFooter>
                  <Button
                    variant="outline"
                    onClick={() => setAddOpen(false)}
                  >
                    Cancel
                  </Button>
                  <Button onClick={handleAddReport} disabled={adding}>
                    {adding ? (
                      <Loader2 className="mr-2 h-4 w-4 animate-spin" />
                    ) : null}
                    Add Report
                  </Button>
                </DialogFooter>
              </DialogContent>
            </Dialog>

            <TooltipProvider>
              <Tooltip>
                <TooltipTrigger asChild>
                  <Button
                    variant="outline"
                    size="icon"
                    onClick={() => loadReports()}
                    disabled={loadState === 'loading'}
                  >
                    {loadState === 'loading' ? (
                      <Loader2 className="h-4 w-4 animate-spin" />
                    ) : (
                      <RefreshCw className="h-4 w-4" />
                    )}
                  </Button>
                </TooltipTrigger>
                <TooltipContent>Refresh data</TooltipContent>
              </Tooltip>
            </TooltipProvider>

            <Dialog open={settingsOpen} onOpenChange={setSettingsOpen}>
              <DialogTrigger asChild>
                <Button variant="outline" size="icon">
                  <Settings className="h-4 w-4" />
                </Button>
              </DialogTrigger>
              <DialogContent className="sm:max-w-md">
                <DialogHeader>
                  <DialogTitle className="flex items-center gap-2">
                    <Database className="h-5 w-5 text-blue-600" />
                    Supabase Settings
                  </DialogTitle>
                  <DialogDescription>
                    Configure your Supabase project URL and publishable key.
                    These are stored locally in your browser.
                  </DialogDescription>
                </DialogHeader>
                <div className="space-y-4 py-4">
                  <div className="space-y-2">
                    <Label htmlFor="supabase-url">Project URL</Label>
                    <Input
                      id="supabase-url"
                      placeholder="https://your-project.supabase.co"
                      value={settingsForm.url}
                      onChange={(e) =>
                        setSettingsForm((prev) => ({
                          ...prev,
                          url: e.target.value,
                        }))
                      }
                    />
                  </div>
                  <div className="space-y-2">
                    <Label htmlFor="supabase-key">Publishable / Anon Key</Label>
                    <Input
                      id="supabase-key"
                      type="password"
                      placeholder="sb_publishable_... or eyJ..."
                      value={settingsForm.anonKey}
                      onChange={(e) =>
                        setSettingsForm((prev) => ({
                          ...prev,
                          anonKey: e.target.value,
                        }))
                      }
                    />
                  </div>
                  <div className="rounded-lg border border-blue-200 bg-blue-50 p-3 text-xs text-blue-800 dark:border-blue-900 dark:bg-blue-950 dark:text-blue-300">
                    You can find these in your Supabase dashboard under Settings
                    &rarr; API. The key is stored only in your browser&apos;s
                    local storage.
                  </div>
                </div>
                <DialogFooter>
                  <Button
                    variant="outline"
                    onClick={() => setSettingsOpen(false)}
                  >
                    Cancel
                  </Button>
                  <Button onClick={handleSaveSettings}>
                    Save &amp; Connect
                  </Button>
                </DialogFooter>
              </DialogContent>
            </Dialog>
          </div>
        </div>
      </header>

      <main className="mx-auto max-w-7xl space-y-6 px-6 py-8">
        {/* Error banner */}
        {loadState === 'error' && (
          <Card className="border-red-200 bg-red-50 dark:border-red-900 dark:bg-red-950/50">
            <CardContent className="flex items-start gap-3 pt-6">
              <AlertCircle className="mt-0.5 h-5 w-5 shrink-0 text-red-600 dark:text-red-400" />
              <div className="flex-1">
                <p className="font-medium text-red-900 dark:text-red-200">
                  {isConfigured ? 'Connection Error' : 'Supabase Not Configured'}
                </p>
                <p className="mt-1 text-sm text-red-700 dark:text-red-300">
                  {errorMsg}
                </p>
                <Button
                  variant="outline"
                  size="sm"
                  className="mt-3 border-red-300 text-red-700 hover:bg-red-100 dark:border-red-800 dark:text-red-300 dark:hover:bg-red-900/30"
                  onClick={() => setSettingsOpen(true)}
                >
                  <Settings className="mr-2 h-3.5 w-3.5" />
                  Open Settings
                </Button>
              </div>
            </CardContent>
          </Card>
        )}

        {/* Connection status */}
        {isConfigured && loadState !== 'error' && (
          <div className="flex items-center gap-2 text-xs text-slate-500 dark:text-slate-400">
            <span className="inline-flex h-2 w-2 rounded-full bg-green-500" />
            Connected to{' '}
            <span className="font-medium text-slate-700 dark:text-slate-300">
              {config?.url}
            </span>
          </div>
        )}

        {/* Stats cards */}
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
          <StatCard
            icon={<AlertCircle className="h-5 w-5" />}
            label="Open Reports"
            value={stats.openCount}
            accent="from-blue-500 to-blue-600"
            subtext={`${stats.total} total reports`}
          />
          <StatCard
            icon={<CheckCircle2 className="h-5 w-5" />}
            label="Resolved"
            value={stats.resolvedCount}
            accent="from-green-500 to-green-600"
            subtext={
              stats.total > 0
                ? `${Math.round((stats.resolvedCount / stats.total) * 100)}% of all`
                : '0% of all'
            }
          />
          <StatCard
            icon={<TrendingUp className="h-5 w-5" />}
            label="Total Reports"
            value={stats.total}
            accent="from-slate-500 to-slate-600"
            subtext={`${categories.length} unique categories`}
          />
        </div>

        {/* Charts */}
        {loadState === 'success' && stats.total > 0 && (
          <div className="grid grid-cols-1 gap-6 lg:grid-cols-2">
            <Card>
              <CardHeader>
                <CardTitle className="text-lg">
                  Open Reports by Category
                </CardTitle>
                <CardDescription>
                  Distribution of report names across all open reports
                </CardDescription>
              </CardHeader>
              <CardContent>
                {stats.categoryChartData.length === 0 ? (
                  <div className="flex h-[280px] items-center justify-center text-sm text-slate-400">
                    No open reports to display
                  </div>
                ) : (
                  <ResponsiveContainer width="100%" height={280}>
                    <BarChart
                      data={stats.categoryChartData}
                      layout="vertical"
                      margin={{ top: 10, right: 20, left: 10, bottom: 0 }}
                    >
                      <CartesianGrid
                        strokeDasharray="3 3"
                        className="stroke-slate-200 dark:stroke-slate-700"
                        horizontal={false}
                      />
                      <XAxis
                        type="number"
                        tick={{
                          fontSize: 12,
                          fill: 'hsl(var(--muted-foreground))',
                        }}
                        axisLine={false}
                        tickLine={false}
                        allowDecimals={false}
                      />
                      <YAxis
                        type="category"
                        dataKey="name"
                        width={120}
                        tick={{
                          fontSize: 12,
                          fill: 'hsl(var(--muted-foreground))',
                        }}
                        axisLine={false}
                        tickLine={false}
                      />
                      <RechartsTooltip
                        cursor={{ fill: 'hsl(var(--muted))' }}
                        contentStyle={{
                          borderRadius: '8px',
                          border: '1px solid hsl(var(--border))',
                          fontSize: '12px',
                        }}
                      />
                      <Bar
                        dataKey="value"
                        radius={[0, 6, 6, 0]}
                        maxBarSize={30}
                      >
                        {stats.categoryChartData.map((entry, index) => (
                          <Cell key={`cell-${index}`} fill={entry.fill} />
                        ))}
                      </Bar>
                    </BarChart>
                  </ResponsiveContainer>
                )}
              </CardContent>
            </Card>

            <Card>
              <CardHeader>
                <CardTitle className="text-lg">
                  Open Reports by Location
                </CardTitle>
                <CardDescription>
                  Top locations with open reports
                </CardDescription>
              </CardHeader>
              <CardContent>
                {stats.locationChartData.length === 0 ? (
                  <div className="flex h-[280px] items-center justify-center text-sm text-slate-400">
                    No open reports to display
                  </div>
                ) : (
                  <div className="flex items-center gap-4">
                    <ResponsiveContainer width="55%" height={280}>
                      <PieChart>
                        <Pie
                          data={stats.locationChartData}
                          dataKey="value"
                          nameKey="name"
                          cx="50%"
                          cy="50%"
                          innerRadius={50}
                          outerRadius={100}
                          paddingAngle={2}
                        >
                          {stats.locationChartData.map((entry, index) => (
                            <Cell
                              key={`cell-${index}`}
                              fill={getColorForCategory(entry.name)}
                            />
                          ))}
                        </Pie>
                        <RechartsTooltip
                          contentStyle={{
                            borderRadius: '8px',
                            border: '1px solid hsl(var(--border))',
                            fontSize: '12px',
                          }}
                        />
                      </PieChart>
                    </ResponsiveContainer>
                    <div className="flex-1 space-y-2">
                      {stats.locationChartData.map((entry) => (
                        <div
                          key={entry.name}
                          className="flex items-center justify-between text-sm"
                        >
                          <div className="flex items-center gap-2">
                            <span
                              className="inline-block h-3 w-3 rounded-sm"
                              style={{
                                backgroundColor: getColorForCategory(
                                  entry.name
                                ),
                              }}
                            />
                            <span className="text-slate-700 dark:text-slate-300">
                              {entry.name}
                            </span>
                          </div>
                          <span className="font-semibold text-slate-900 dark:text-white">
                            {entry.value}
                          </span>
                        </div>
                      ))}
                    </div>
                  </div>
                )}
              </CardContent>
            </Card>
          </div>
        )}

        {/* Open reports table */}
        <Card>
          <CardHeader>
            <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
              <div>
                <CardTitle className="text-lg flex items-center gap-2">
                  Open Reports
                  <Badge variant="secondary" className="ml-1">
                    {filteredReports.length}
                  </Badge>
                </CardTitle>
                <CardDescription>
                  Reports that are not yet resolved — take action to resolve or
                  delete
                </CardDescription>
              </div>
              <div className="flex flex-wrap items-center gap-2">
                <div className="relative">
                  <Input
                    placeholder="Search reports..."
                    value={search}
                    onChange={(e) => setSearch(e.target.value)}
                    className="h-9 w-48 pr-8"
                  />
                  {search && (
                    <button
                      onClick={() => setSearch('')}
                      className="absolute right-2 top-1/2 -translate-y-1/2 text-xs text-slate-400 hover:text-slate-600"
                    >
                      Clear
                    </button>
                  )}
                </div>
                <Select
                  value={categoryFilter}
                  onValueChange={setCategoryFilter}
                >
                  <SelectTrigger className="h-9 w-[160px]">
                    <Filter className="mr-1 h-3.5 w-3.5 text-slate-400" />
                    <SelectValue placeholder="Category" />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="all">All categories</SelectItem>
                    {categories.map((c) => (
                      <SelectItem key={c} value={c}>
                        {c}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>
            </div>
          </CardHeader>
          <CardContent className="p-0">
            {loadState === 'loading' && (
              <div className="flex h-64 items-center justify-center">
                <Loader2 className="h-8 w-8 animate-spin text-slate-400" />
              </div>
            )}

            {loadState === 'success' && filteredReports.length === 0 && (
              <div className="flex h-64 flex-col items-center justify-center gap-2 text-slate-400">
                <CheckCircle2 className="h-10 w-10 text-green-500" />
                <p className="text-sm font-medium">
                  {stats.total === 0
                    ? 'No reports in the database yet'
                    : 'No open reports match your filters'}
                </p>
                <p className="text-xs">
                  {stats.total === 0
                    ? 'Click "New Report" to add one'
                    : 'All resolved or adjust your search'}
                </p>
              </div>
            )}

            {loadState === 'success' && filteredReports.length > 0 && (
              <Table>
                <TableHeader>
                  <TableRow className="hover:bg-transparent">
                    <TableHead className="min-w-[200px]">
                      Category / Name
                    </TableHead>
                    <TableHead className="min-w-[200px]">
                      Description
                    </TableHead>
                    <TableHead>Location</TableHead>
                    <TableHead className="hidden sm:table-cell">
                      Filed
                    </TableHead>
                    <TableHead className="w-[50px] text-right">
                      Actions
                    </TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {filteredReports.map((report) => (
                    <TableRow key={report.id}>
                      <TableCell>
                        <div className="flex items-center gap-2">
                          <span
                            className="inline-block h-2.5 w-2.5 shrink-0 rounded-full"
                            style={{
                              backgroundColor: getColorForCategory(
                                report.name
                              ),
                            }}
                          />
                          <span className="font-medium text-slate-900 dark:text-white">
                            {report.name}
                          </span>
                        </div>
                      </TableCell>
                      <TableCell>
                        <div className="max-w-sm">
                          {report.description ? (
                            <p className="truncate text-sm text-slate-600 dark:text-slate-300">
                              {report.description}
                            </p>
                          ) : (
                            <span className="text-sm text-slate-400">
                              No description
                            </span>
                          )}
                        </div>
                      </TableCell>
                      <TableCell>
                        {report.location ? (
                          <div className="flex items-center gap-1.5 text-sm text-slate-600 dark:text-slate-300">
                            <MapPin className="h-3.5 w-3.5 text-slate-400" />
                            <span className="max-w-[140px] truncate">
                              {report.location}
                            </span>
                          </div>
                        ) : (
                          <span className="text-sm text-slate-400">
                            Unknown
                          </span>
                        )}
                      </TableCell>
                      <TableCell className="hidden sm:table-cell text-sm text-slate-500 dark:text-slate-400">
                        {formatRelativeTime(report.created_at)}
                      </TableCell>
                      <TableCell className="text-right">
                        <DropdownMenu>
                          <DropdownMenuTrigger asChild>
                            <Button
                              variant="ghost"
                              size="icon"
                              className="h-8 w-8"
                              disabled={updatingId === report.id}
                            >
                              {updatingId === report.id ? (
                                <Loader2 className="h-4 w-4 animate-spin" />
                              ) : (
                                <MoreHorizontal className="h-4 w-4" />
                              )}
                            </Button>
                          </DropdownMenuTrigger>
                          <DropdownMenuContent align="end" className="w-48">
                            <DropdownMenuLabel>Actions</DropdownMenuLabel>
                            <DropdownMenuItem
                              onClick={() =>
                                toggleResolved(report.id, report.is_resolved)
                              }
                            >
                              <CheckCircle2 className="mr-2 h-3.5 w-3.5" />
                              Mark Resolved
                            </DropdownMenuItem>
                            <DropdownMenuSeparator />
                            <DropdownMenuItem
                              className="text-red-600 focus:text-red-600 dark:text-red-400 dark:focus:text-red-400"
                              onClick={() => deleteReport(report.id)}
                            >
                              <AlertCircle className="mr-2 h-3.5 w-3.5" />
                              Delete Report
                            </DropdownMenuItem>
                          </DropdownMenuContent>
                        </DropdownMenu>
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            )}
          </CardContent>
        </Card>

        {/* Resolved reports summary */}
        {loadState === 'success' &&
          stats.resolvedCount > 0 && (
            <Card>
              <CardHeader>
                <CardTitle className="text-lg flex items-center gap-2">
                  <CheckCircle2 className="h-5 w-5 text-green-500" />
                  Resolved Reports
                  <Badge variant="secondary" className="ml-1">
                    {stats.resolvedCount}
                  </Badge>
                </CardTitle>
                <CardDescription>
                  Reports that have been marked as resolved
                </CardDescription>
              </CardHeader>
              <CardContent className="p-0">
                <Table>
                  <TableHeader>
                    <TableRow className="hover:bg-transparent">
                      <TableHead className="min-w-[200px]">
                        Category / Name
                      </TableHead>
                      <TableHead className="min-w-[200px]">
                        Description
                      </TableHead>
                      <TableHead>Location</TableHead>
                      <TableHead className="hidden sm:table-cell">
                        Filed
                      </TableHead>
                      <TableHead className="w-[50px] text-right">
                        Actions
                      </TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {allReports
                      .filter((r) => r.is_resolved)
                      .map((report) => (
                        <TableRow key={report.id} className="opacity-60">
                          <TableCell>
                            <div className="flex items-center gap-2">
                              <span
                                className="inline-block h-2.5 w-2.5 shrink-0 rounded-full"
                                style={{
                                  backgroundColor: getColorForCategory(
                                    report.name
                                  ),
                                }}
                              />
                              <span className="font-medium text-slate-900 dark:text-white">
                                {report.name}
                              </span>
                            </div>
                          </TableCell>
                          <TableCell>
                            <div className="max-w-sm">
                              {report.description ? (
                                <p className="truncate text-sm text-slate-600 dark:text-slate-300">
                                  {report.description}
                                </p>
                              ) : (
                                <span className="text-sm text-slate-400">
                                  No description
                                </span>
                              )}
                            </div>
                          </TableCell>
                          <TableCell>
                            {report.location ? (
                              <div className="flex items-center gap-1.5 text-sm text-slate-600 dark:text-slate-300">
                                <MapPin className="h-3.5 w-3.5 text-slate-400" />
                                <span className="max-w-[140px] truncate">
                                  {report.location}
                                </span>
                              </div>
                            ) : (
                              <span className="text-sm text-slate-400">
                                Unknown
                              </span>
                            )}
                          </TableCell>
                          <TableCell className="hidden sm:table-cell text-sm text-slate-500 dark:text-slate-400">
                            {formatRelativeTime(report.created_at)}
                          </TableCell>
                          <TableCell className="text-right">
                            <DropdownMenu>
                              <DropdownMenuTrigger asChild>
                                <Button
                                  variant="ghost"
                                  size="icon"
                                  className="h-8 w-8"
                                  disabled={updatingId === report.id}
                                >
                                  {updatingId === report.id ? (
                                    <Loader2 className="h-4 w-4 animate-spin" />
                                  ) : (
                                    <MoreHorizontal className="h-4 w-4" />
                                  )}
                                </Button>
                              </DropdownMenuTrigger>
                              <DropdownMenuContent
                                align="end"
                                className="w-48"
                              >
                                <DropdownMenuItem
                                  onClick={() =>
                                    toggleResolved(
                                      report.id,
                                      report.is_resolved
                                    )
                                  }
                                >
                                  <Clock className="mr-2 h-3.5 w-3.5" />
                                  Reopen Report
                                </DropdownMenuItem>
                              </DropdownMenuContent>
                            </DropdownMenu>
                          </TableCell>
                        </TableRow>
                      ))}
                  </TableBody>
                </Table>
              </CardContent>
            </Card>
          )}
      </main>
    </div>
  );
}

function StatCard({
  icon,
  label,
  value,
  accent,
  subtext,
}: {
  icon: React.ReactNode;
  label: string;
  value: number;
  accent: string;
  subtext: string;
}) {
  return (
    <Card className="overflow-hidden transition-shadow hover:shadow-md">
      <CardContent className="p-5">
        <div className="flex items-center justify-between">
          <div
            className={`flex h-10 w-10 items-center justify-center rounded-xl bg-gradient-to-br ${accent} text-white shadow-lg`}
          >
            {icon}
          </div>
        </div>
        <div className="mt-3">
          <p className="text-3xl font-bold tracking-tight text-slate-900 dark:text-white">
            {value}
          </p>
          <p className="mt-0.5 text-sm font-medium text-slate-700 dark:text-slate-300">
            {label}
          </p>
          <p className="mt-0.5 text-xs text-slate-400">{subtext}</p>
        </div>
      </CardContent>
    </Card>
  );
}
