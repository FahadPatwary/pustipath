/**
 * Bangladesh Geo Service
 *
 * Sourced from the bundled local dataset (`src/lib/locations/*.json`) — the
 * SAME data the mobile app uses — so division/district/upazila names are
 * byte-identical across web and app. This is what makes zone matching
 * (areas ↔ users ↔ CHW assignments) connect reliably.
 *
 * Provides hierarchical location data: Division → District → Upazila.
 *
 * The JSON files are phpMyAdmin exports: a top-level array whose element with
 * `type === 'table'` carries the records in its `data` field.
 */

import divisionsRaw from '@/lib/locations/divisions.json'
import districtsRaw from '@/lib/locations/districts.json'
import upazilasRaw from '@/lib/locations/upazilas.json'

export interface Division {
  _id: string
  division: string
  divisionbn: string
}

export interface District {
  _id: string
  district: string
  districtbn: string
  upazilla: string[]
}

export interface LocationData {
  division: string
  divisionBn: string
  district: string
  districtBn: string
  upazila: string
}

// ─── Parse the phpMyAdmin export format ───────────────────────────────────────
function tableData(raw: unknown): Record<string, string>[] {
  if (!Array.isArray(raw)) return []
  const table = raw.find(
    (e) => e && typeof e === 'object' && (e as { type?: string }).type === 'table'
  ) as { data?: Record<string, string>[] } | undefined
  return table?.data ?? []
}

interface RawDivision { id: string; name: string; bn_name: string }
interface RawDistrict { id: string; division_id: string; name: string; bn_name: string }
interface RawUpazila { id: string; district_id: string; name: string; bn_name: string }

const RAW_DIVISIONS = tableData(divisionsRaw) as unknown as RawDivision[]
const RAW_DISTRICTS = tableData(districtsRaw) as unknown as RawDistrict[]
const RAW_UPAZILAS = tableData(upazilasRaw) as unknown as RawUpazila[]

/**
 * All divisions, sorted by English name.
 */
export async function getDivisions(): Promise<Division[]> {
  return RAW_DIVISIONS.map((d) => ({
    _id: d.id,
    division: d.name,
    divisionbn: d.bn_name,
  })).sort((a, b) => a.division.localeCompare(b.division))
}

/**
 * Districts for a division (by division NAME), each with its upazila names.
 */
export async function getDistricts(divisionName: string): Promise<District[]> {
  const division = RAW_DIVISIONS.find((d) => d.name === divisionName)
  if (!division) return []

  const districts = RAW_DISTRICTS.filter((d) => d.division_id === division.id)

  return districts
    .map((d) => ({
      _id: d.id,
      district: d.name,
      districtbn: d.bn_name,
      upazilla: RAW_UPAZILAS.filter((u) => u.district_id === d.id)
        .map((u) => u.name)
        .sort((a, b) => a.localeCompare(b)),
    }))
    .sort((a, b) => a.district.localeCompare(b.district))
}

/**
 * All locations flattened (division → district → upazila).
 */
export async function getAllLocations(): Promise<LocationData[]> {
  const divisions = await getDivisions()
  const allLocations: LocationData[] = []

  for (const division of divisions) {
    const districts = await getDistricts(division.division)
    for (const district of districts) {
      for (const upazila of district.upazilla) {
        allLocations.push({
          division: division.division,
          divisionBn: division.divisionbn,
          district: district.district,
          districtBn: district.districtbn,
          upazila,
        })
      }
    }
  }

  return allLocations
}

/**
 * Search locations by query.
 */
export async function searchLocations(query: string): Promise<LocationData[]> {
  const allLocations = await getAllLocations()
  const lowerQuery = query.toLowerCase()

  return allLocations.filter(
    (loc) =>
      loc.division.toLowerCase().includes(lowerQuery) ||
      loc.divisionBn.includes(query) ||
      loc.district.toLowerCase().includes(lowerQuery) ||
      loc.districtBn.includes(query) ||
      loc.upazila.toLowerCase().includes(lowerQuery)
  )
}

/**
 * Validate that a division/district/upazila combination exists.
 */
export async function validateLocation(
  division: string,
  district: string,
  upazila: string
): Promise<boolean> {
  const districts = await getDistricts(division)
  const districtData = districts.find((d) => d.district === district)
  if (!districtData) return false
  return districtData.upazilla.includes(upazila)
}
