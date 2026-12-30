#include "system_integration.h"

#include <windows.h>

#include <appmodel.h>
#include <flutter/standard_method_codec.h>
#include <shellapi.h>
#include <winrt/Windows.ApplicationModel.h>
#include <winrt/Windows.Foundation.h>

#include <future>
#include <optional>
#include <string>
#include <variant>

namespace {

constexpr wchar_t kRunKey[] =
    L"Software\\Microsoft\\Windows\\CurrentVersion\\Run";
constexpr wchar_t kRunValue[] = L"EventPics Folder Uploader";

// The same name as startup_task in pubspec.yaml.
constexpr wchar_t kStartupTaskId[] = L"EventPicsFolderUploader";

// A Microsoft Store package cannot use the Run key: Windows redirects it. It has
// a startup task instead.
bool IsPackaged() {
  UINT32 length = 0;
  return ::GetCurrentPackageFullName(&length, nullptr) !=
         APPMODEL_ERROR_NO_PACKAGE;
}

std::wstring StartCommand() {
  std::wstring path(32768, L'\0');
  path.resize(::GetModuleFileNameW(nullptr, path.data(),
                                   static_cast<DWORD>(path.size())));
  return L"\"" + path + L"\"";
}

// Only true for this copy of the app, not for one in another folder.
bool IsAutostartEnabled() {
  std::wstring value(32768, L'\0');
  DWORD bytes = static_cast<DWORD>(value.size() * sizeof(wchar_t));
  if (::RegGetValueW(HKEY_CURRENT_USER, kRunKey, kRunValue, RRF_RT_REG_SZ,
                     nullptr, value.data(), &bytes) != ERROR_SUCCESS) {
    return false;
  }
  return StartCommand() == value.c_str();
}

void SetAutostart(bool enabled) {
  if (enabled) {
    const std::wstring command = StartCommand();
    ::RegSetKeyValueW(
        HKEY_CURRENT_USER, kRunKey, kRunValue, REG_SZ, command.c_str(),
        static_cast<DWORD>((command.size() + 1) * sizeof(wchar_t)));
  } else {
    ::RegDeleteKeyValueW(HKEY_CURRENT_USER, kRunKey, kRunValue);
  }
}

// Changes the startup task of the package if asked to and returns its state.
// Empty when Windows gives no answer.
std::optional<bool> PackagedAutostart(std::optional<bool> enable) {
  using winrt::Windows::ApplicationModel::StartupTask;
  using winrt::Windows::ApplicationModel::StartupTaskState;
  // Waiting for WinRT is not allowed on the main thread.
  return std::async(std::launch::async, [enable]() -> std::optional<bool> {
           winrt::init_apartment();
           try {
             const auto task = StartupTask::GetAsync(kStartupTaskId).get();
             if (enable == true) {
               if (task.RequestEnableAsync().get() ==
                   StartupTaskState::DisabledByUser) {
                 // Only the user can undo this, on this page.
                 ::ShellExecuteW(nullptr, L"open", L"ms-settings:startupapps",
                                 nullptr, nullptr, SW_SHOWNORMAL);
               }
             } else if (enable == false) {
               task.Disable();
             }
             const auto state = task.State();
             return state == StartupTaskState::Enabled ||
                    state == StartupTaskState::EnabledByPolicy;
           } catch (const winrt::hresult_error&) {
             return std::nullopt;
           }
         })
      .get();
}

}  // namespace

std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
RegisterSystemIntegration(flutter::BinaryMessenger* messenger) {
  auto channel =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          messenger, "eventpics/system",
          &flutter::StandardMethodCodec::GetInstance());
  channel->SetMethodCallHandler([](const auto& call, auto result) {
    const auto* argument =
        call.arguments() ? std::get_if<bool>(call.arguments()) : nullptr;
    const bool value = argument && *argument;

    if (call.method_name() == "setKeepAwake") {
      // Lasts until it is changed or this thread, the main thread, ends.
      ::SetThreadExecutionState(
          value ? (ES_CONTINUOUS | ES_SYSTEM_REQUIRED) : ES_CONTINUOUS);
      result->Success(flutter::EncodableValue(value));
    } else if (call.method_name() == "isAutostartEnabled" ||
               call.method_name() == "setAutostart") {
      if (IsPackaged()) {
        const auto state = PackagedAutostart(
            call.method_name() == "setAutostart" ? std::optional<bool>(value)
                                                 : std::nullopt);
        if (state) {
          result->Success(flutter::EncodableValue(*state));
        } else {
          result->Success();
        }
        return;
      }
      if (call.method_name() == "setAutostart") {
        SetAutostart(value);
      }
      result->Success(flutter::EncodableValue(IsAutostartEnabled()));
    } else {
      result->NotImplemented();
    }
  });
  return channel;
}
