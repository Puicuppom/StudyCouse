import { supabase } from './supabase'

export interface Access {
  signedIn: boolean
  canEdit: boolean
}

export async function checkAccess(): Promise<Access> {
  const { data, error } = await supabase.auth.getSession()
  if (error) throw error
  if (!data.session) return { signedIn: false, canEdit: false }

  const { data: canEdit, error: rpcError } = await supabase.rpc('study_can_edit')
  if (rpcError) {
    // PGRST202 = ยังไม่ได้รัน SQL จำกัดสิทธิ์ ฐานข้อมูลจึงยังให้แก้ได้
    if (rpcError.code === 'PGRST202') return { signedIn: true, canEdit: true }
    throw rpcError
  }
  return { signedIn: true, canEdit: canEdit === true }
}
