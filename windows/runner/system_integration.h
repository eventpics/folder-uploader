#ifndef RUNNER_SYSTEM_INTEGRATION_H_
#define RUNNER_SYSTEM_INTEGRATION_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>

#include <memory>

// Native side of lib/core/platform/system_integration.dart.
std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>>
RegisterSystemIntegration(flutter::BinaryMessenger* messenger);

#endif  // RUNNER_SYSTEM_INTEGRATION_H_
