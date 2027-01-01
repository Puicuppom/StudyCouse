import { supabase } from './lib/supabase'

// อยู่นอก #app เพื่อให้ข้อความที่พิมพ์ค้างไว้ไม่หายเมื่อหน้าหลักวาดใหม่
const dialog = document.createElement('dialog')
dialog.className = 'login-dialog'
dialog.innerHTML = `
  <form class="login-form">
    <h2>เข้าสู่ระบบเพื่อแก้ไข</h2>
    <label>อีเมล
      <input type="email" name="email" required autocomplete="username" />
    </label>
    <label>รหัสผ่าน
      <input type="password" name="password" required autocomplete="current-password" />
    </label>
    <p class="login-form__error" role="alert" hidden></p>
    <div class="login-form__actions">
      <button type="button" class="btn btn--secondary login-cancel">ยกเลิก</button>
      <button type="submit" class="btn btn--primary">เข้าสู่ระบบ</button>
    </div>
  </form>
`
document.body.append(dialog)

const form = dialog.querySelector<HTMLFormElement>('form')!
const errorText = dialog.querySelector<HTMLParagraphElement>('.login-form__error')!
const submitButton = dialog.querySelector<HTMLButtonElement>('button[type="submit"]')!
let onSuccess: () => Promise<void> = async () => {}

function showError(message: string): void {
  errorText.textContent = message
  errorText.hidden = !message
}

dialog.querySelector('.login-cancel')!.addEventListener('click', () => dialog.close())

form.addEventListener('submit', async (event) => {
  event.preventDefault()
  const values = new FormData(form)
  showError('')
  submitButton.disabled = true

  try {
    const { error } = await supabase.auth.signInWithPassword({
      email: String(values.get('email') ?? '').trim(),
      password: String(values.get('password') ?? ''),
    })
    if (error) {
      console.error(error)
      showError(
        error.code === 'invalid_credentials'
          ? 'อีเมลหรือรหัสผ่านไม่ถูกต้อง'
          : error.code === 'email_not_confirmed'
            ? 'อีเมลนี้ยังไม่ได้ยืนยัน'
            : 'เข้าสู่ระบบไม่สำเร็จ ลองอีกครั้ง',
      )
      return
    }
    await onSuccess()
    form.reset()
    dialog.close()
  } catch (error) {
    console.error(error)
    showError('ตรวจสิทธิ์ไม่สำเร็จ ลองอีกครั้ง')
  } finally {
    submitButton.disabled = false
  }
})

export function openLogin(done: () => Promise<void>): void {
  onSuccess = done
  showError('')
  dialog.showModal()
}
