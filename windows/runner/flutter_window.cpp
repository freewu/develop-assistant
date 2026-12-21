#include "flutter_window.h"

#include <flutter/method_channel.h>
#include <flutter/standard_method_codec.h>
#include <shellapi.h>

#include <optional>
#include <string>

#include "flutter/generated_plugin_registrant.h"

namespace {

// Opens a URL with the system default browser or mail client.
std::wstring Utf8ToWide(const std::string& utf8) {
  if (utf8.empty()) return std::wstring();
  const int size = ::MultiByteToWideChar(
      CP_UTF8, MB_ERR_INVALID_CHARS, utf8.data(),
      static_cast<int>(utf8.size()), nullptr, 0);
  if (size <= 0) return std::wstring();
  std::wstring wide(size, L'\0');
  if (::MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, utf8.data(),
                            static_cast<int>(utf8.size()), wide.data(),
                            size) <= 0) {
    return std::wstring();
  }
  return wide;
}

}  // namespace

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());

  flutter::MethodChannel<> external_link_channel(
      flutter_controller_->engine()->messenger(),
      "develop_assistant/external_link",
      &flutter::StandardMethodCodec::GetInstance());
  external_link_channel.SetMethodCallHandler(
      [](const flutter::MethodCall<>& call,
         std::unique_ptr<flutter::MethodResult<>> result) {
        if (call.method_name() != "open") {
          result->NotImplemented();
          return;
        }
        const auto* uri = std::get_if<std::string>(call.arguments());
        if (uri == nullptr || uri->empty()) {
          result->Success(flutter::EncodableValue(false));
          return;
        }
        const std::wstring wide_uri = Utf8ToWide(*uri);
        if (wide_uri.empty()) {
          result->Success(flutter::EncodableValue(false));
          return;
        }
        const INT_PTR opened = reinterpret_cast<INT_PTR>(::ShellExecuteW(
            nullptr, L"open", wide_uri.c_str(), nullptr, nullptr,
            SW_SHOWNORMAL));
        result->Success(flutter::EncodableValue(opened > 32));
      });

  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    this->Show();
  });

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
    case WM_CLOSE:
      // Never destroy the Flutter view controller synchronously from
      // WM_CLOSE: Dart may be on the stack (e.g. Window.close()), and engine
      // shutdown requires Dart_EnterIsolate with no isolate entered. Quit the
      // message loop and destroy the window in main.cpp instead.
      PostQuitMessage(0);
      return 0;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
