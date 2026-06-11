/**
 * Bangladesh Location API Integration
 * Fetches divisions, districts, upazilas, and unions from Bangladesh Geocode API
 */

export interface Division {
  id: string
  name: string
  bn_name: string
  lat: string
  long: string
}

export interface District {
  id: string
  division_id: string
  name: string
  bn_name: string
  lat: string
  long: string
}

export interface Upazila {
  id: string
  district_id: string
  name: string
  bn_name: string
}

export interface Union {
  id: string
  upazilla_id: string
  name: string
  bn_name: string
}

export interface LocationHierarchy {
  division: Division | null
  district: District | null
  upazila: Upazila | null
  union: Union | null
}

// Bangladesh Geocode API base URL
const API_BASE = 'https://bdapis.com/api/v1.2'

// Cache for API responses (in-memory cache for development)
const cache = new Map<string, { data: any; timestamp: number }>()
const CACHE_DURATION = 1000 * 60 * 60 // 1 hour

function getCached<T>(key: string): T | null {
  const cached = cache.get(key)
  if (cached && Date.now() - cached.timestamp < CACHE_DURATION) {
    return cached.data as T
  }
  cache.delete(key)
  return null
}

function setCache(key: string, data: any) {
  cache.set(key, { data, timestamp: Date.now() })
}

/**
 * Fetch all divisions in Bangladesh
 */
export async function getDivisions(): Promise<Division[]> {
  const cacheKey = 'divisions'
  const cached = getCached<Division[]>(cacheKey)
  if (cached) return cached

  try {
    const response = await fetch(`${API_BASE}/divisions`, {
      next: { revalidate: 3600 }, // Cache for 1 hour
    })
    
    if (!response.ok) {
      throw new Error('Failed to fetch divisions')
    }

    const result = await response.json()
    const divisions = result.data || []
    setCache(cacheKey, divisions)
    return divisions
  } catch (error) {
    console.error('Error fetching divisions:', error)
    return []
  }
}

/**
 * Fetch districts by division ID
 */
export async function getDistrictsByDivision(divisionId: string): Promise<District[]> {
  const cacheKey = `districts-${divisionId}`
  const cached = getCached<District[]>(cacheKey)
  if (cached) return cached

  try {
    const response = await fetch(`${API_BASE}/division/${divisionId}`, {
      next: { revalidate: 3600 },
    })
    
    if (!response.ok) {
      throw new Error('Failed to fetch districts')
    }

    const result = await response.json()
    const districts = result.data?.districts || []
    setCache(cacheKey, districts)
    return districts
  } catch (error) {
    console.error('Error fetching districts:', error)
    return []
  }
}

/**
 * Fetch all districts
 */
export async function getAllDistricts(): Promise<District[]> {
  const cacheKey = 'all-districts'
  const cached = getCached<District[]>(cacheKey)
  if (cached) return cached

  try {
    const divisions = await getDivisions()
    const allDistricts: District[] = []

    for (const division of divisions) {
      const districts = await getDistrictsByDivision(division.id)
      allDistricts.push(...districts)
    }

    setCache(cacheKey, allDistricts)
    return allDistricts
  } catch (error) {
    console.error('Error fetching all districts:', error)
    return []
  }
}

/**
 * Fetch upazilas by district ID
 */
export async function getUpazilasByDistrict(districtId: string): Promise<Upazila[]> {
  const cacheKey = `upazilas-${districtId}`
  const cached = getCached<Upazila[]>(cacheKey)
  if (cached) return cached

  try {
    const response = await fetch(`${API_BASE}/district/${districtId}`, {
      next: { revalidate: 3600 },
    })
    
    if (!response.ok) {
      throw new Error('Failed to fetch upazilas')
    }

    const result = await response.json()
    const upazilas = result.data?.upazillas || []
    setCache(cacheKey, upazilas)
    return upazilas
  } catch (error) {
    console.error('Error fetching upazilas:', error)
    return []
  }
}

/**
 * Fetch unions by upazila ID
 */
export async function getUnionsByUpazila(upazilaId: string): Promise<Union[]> {
  const cacheKey = `unions-${upazilaId}`
  const cached = getCached<Union[]>(cacheKey)
  if (cached) return cached

  try {
    const response = await fetch(`${API_BASE}/upazilla/${upazilaId}`, {
      next: { revalidate: 3600 },
    })
    
    if (!response.ok) {
      throw new Error('Failed to fetch unions')
    }

    const result = await response.json()
    const unions = result.data?.unions || []
    setCache(cacheKey, unions)
    return unions
  } catch (error) {
    console.error('Error fetching unions:', error)
    return []
  }
}

/**
 * Get location hierarchy (division -> district -> upazila -> union)
 */
export async function getLocationHierarchy(
  divisionId?: string,
  districtId?: string,
  upazilaId?: string
): Promise<LocationHierarchy> {
  const hierarchy: LocationHierarchy = {
    division: null,
    district: null,
    upazila: null,
    union: null,
  }

  try {
    if (divisionId) {
      const divisions = await getDivisions()
      hierarchy.division = divisions.find(d => d.id === divisionId) || null
    }

    if (districtId && divisionId) {
      const districts = await getDistrictsByDivision(divisionId)
      hierarchy.district = districts.find(d => d.id === districtId) || null
    }

    if (upazilaId && districtId) {
      const upazilas = await getUpazilasByDistrict(districtId)
      hierarchy.upazila = upazilas.find(u => u.id === upazilaId) || null
    }
  } catch (error) {
    console.error('Error fetching location hierarchy:', error)
  }

  return hierarchy
}

/**
 * Format location as a readable string
 */
export function formatLocation(hierarchy: LocationHierarchy, language: 'en' | 'bn' = 'en'): string {
  const parts: string[] = []

  if (hierarchy.union) {
    parts.push(language === 'bn' ? hierarchy.union.bn_name : hierarchy.union.name)
  }
  if (hierarchy.upazila) {
    parts.push(language === 'bn' ? hierarchy.upazila.bn_name : hierarchy.upazila.name)
  }
  if (hierarchy.district) {
    parts.push(language === 'bn' ? hierarchy.district.bn_name : hierarchy.district.name)
  }
  if (hierarchy.division) {
    parts.push(language === 'bn' ? hierarchy.division.bn_name : hierarchy.division.name)
  }

  return parts.join(', ')
}

/**
 * Search locations by name
 */
export async function searchLocations(query: string): Promise<{
  divisions: Division[]
  districts: District[]
  upazilas: Upazila[]
}> {
  const searchTerm = query.toLowerCase()
  
  const divisions = await getDivisions()
  const allDistricts = await getAllDistricts()

  const matchedDivisions = divisions.filter(d => 
    d.name.toLowerCase().includes(searchTerm) || 
    d.bn_name.includes(query)
  )

  const matchedDistricts = allDistricts.filter(d => 
    d.name.toLowerCase().includes(searchTerm) || 
    d.bn_name.includes(query)
  )

  // For upazilas, we'd need to fetch from matched districts
  const upazilas: Upazila[] = []
  for (const district of matchedDistricts.slice(0, 5)) {
    const districtUpazilas = await getUpazilasByDistrict(district.id)
    upazilas.push(...districtUpazilas.filter(u => 
      u.name.toLowerCase().includes(searchTerm) || 
      u.bn_name.includes(query)
    ))
  }

  return {
    divisions: matchedDivisions,
    districts: matchedDistricts,
    upazilas: upazilas.slice(0, 10),
  }
}
