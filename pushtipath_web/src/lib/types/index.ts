export type UserRole =
  | 'super_admin'
  | 'health_admin'
  | 'chw'
  | 'data_analyst'
  | 'gov_official'
  | 'ngo_partner'
  | 'program_manager'
  | 'tech_support'
  | 'acm'
  | 'mother'
  | 'volunteer'

export type UserStatus = 'active' | 'inactive' | 'suspended' | 'pending'

export type NutritionStatus = 'normal' | 'moderate' | 'severe'

export interface UserProfile {
  id: string
  email?: string
  phone_number?: string
  phone?: string
  full_name: string
  role: UserRole
  status?: UserStatus
  
  // Geographic location (Bangladesh)
  division?: string
  district?: string
  upazila?: string
  village?: string
  union_name?: string
  post_code?: string
  
  // Generated columns for web dashboard
  division_id?: string
  district_id?: string
  upazila_id?: string
  
  // Web dashboard specific
  organization?: string
  created_by?: string
  
  // Metadata
  is_active: boolean
  created_at: string
  updated_at: string
  last_login?: string
}

export interface Area {
  id: string
  name: string
  region?: string
  geojson?: Record<string, unknown>
  
  // Bangladesh location hierarchy (web dashboard)
  division?: string
  district?: string
  upazila?: string
  union_name?: string
  division_id?: string
  district_id?: string
  upazila_id?: string
  union_id?: string
  
  // Metadata
  description?: string
  population?: number
  is_active?: boolean
  created_at: string
  updated_at?: string
  created_by?: string
}

export interface ChwAreaAssignment {
  id: string
  chw_id: string
  area_id: string
  assigned_at: string
  assigned_by?: string
  is_active: boolean
  chw?: UserProfile
  area?: Area
}

export interface Child {
  id: string
  name: string
  date_of_birth: string
  gender: 'male' | 'female' | 'other'
  mother_id: string
  area_id?: string
  guardian_name?: string
  village?: string
  
  // Additional fields from existing schema
  birth_weight_kg?: number
  birth_order?: number
  is_premature?: boolean
  congenital_diseases?: string[]
  allergies?: string[]
  vaccination_status?: Record<string, unknown>
  current_risk_status?: 'green' | 'yellow' | 'red'
  last_assessment_date?: string
  is_under_treatment?: boolean
  father_name?: string
  father_education?: string
  mother_education?: string
  monthly_income_bdt?: number
  is_active: boolean
  
  created_at: string
  updated_at: string
  mother?: UserProfile
  area?: Area
  latest_metric?: AnthropometricMetric
  latest_assessment?: AiAssessmentResult
}

export interface AnthropometricMetric {
  id: string
  child_id: string
  
  // Measurements (existing schema uses different names)
  weight_kg?: number
  height_cm?: number
  muac_cm?: number
  head_circumference_cm?: number
  
  // Z-scores
  weight_for_age_z?: number
  height_for_age_z?: number
  weight_for_height_z?: number
  muac_z?: number
  
  // WHO classifications
  stunting_status?: NutritionStatus
  wasting_status?: NutritionStatus
  underweight_status?: NutritionStatus
  nutrition_status: NutritionStatus
  
  // Age
  age_months: number
  
  // Assessment metadata
  assessment_method?: 'ai_vision' | 'chw_manual' | 'self_report'
  ai_confidence_score?: number
  is_verified_by_chw?: boolean
  verified_at?: string
  verified_by?: string
  notes?: string
  photo_references?: string[]
  
  // Timestamps (existing schema uses measured_at, web uses recorded_at)
  measured_at: string
  recorded_at: string
  recorded_by: string
  created_at: string
}

export interface AiAssessmentResult {
  id: string
  child_id: string
  metric_id?: string
  
  // Images (existing schema uses different names)
  face_photo_url: string
  arm_photo_url?: string
  face_image_url: string  // Generated alias
  arm_image_url?: string  // Generated alias
  
  // Core AI output
  malnutrition_risk_score: number
  predicted_class: 'green' | 'yellow' | 'red'
  
  // Aliases for web dashboard
  risk_score: number
  confidence: number
  is_at_risk: boolean
  malnutrition_type?: 'stunted' | 'wasted' | 'underweight' | 'normal'
  
  // Explainability
  face_heatmap_url?: string
  arm_heatmap_url?: string
  feature_importance?: Record<string, unknown>
  
  // Model metadata
  model_version?: string
  inference_time_ms?: number
  device_info?: Record<string, unknown>
  
  // CHW override
  chw_override?: boolean
  chw_override_status?: 'green' | 'yellow' | 'red'
  chw_override_reason?: string
  
  // Timestamps
  assessed_at: string
  assessed_by: string
  created_at: string
}

export interface DashboardStats {
  total_children: number
  severe_malnutrition: number
  moderate_malnutrition: number
  normal: number
  scans_this_week: number
  active_chws: number
}
