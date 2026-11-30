import { registerPlugin } from "@capacitor/core";

export type NativeAuthMode = "signin" | "signup";

export interface NativeAuthCredentials {
  cancelled: boolean;
  email?: string;
  name?: string;
  partnerEmail?: string;
  password?: string;
}

export interface NativeTextInputResult {
  cancelled: boolean;
  text?: string;
}

export interface NativeTextInputOptions {
  title: string;
  description?: string;
  hint: string;
  initialValue?: string;
  confirmText?: string;
  maxLength?: number;
  singleLine?: boolean;
  allowEmpty?: boolean;
  inputType?: "text" | "email" | "password";
}

interface NativeAuthPlugin {
  showPersonalCredentialsDialog(options: { mode: NativeAuthMode }): Promise<NativeAuthCredentials>;
  showCredentialsDialog(options: { mode: NativeAuthMode }): Promise<NativeAuthCredentials>;
  showTextInputDialog(options: NativeTextInputOptions): Promise<NativeTextInputResult>;
}

export const NativeAuth = registerPlugin<NativeAuthPlugin>("NativeAuth");
