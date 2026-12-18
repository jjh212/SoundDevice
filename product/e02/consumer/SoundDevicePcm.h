#pragma once

#if !defined(_M_X64) && !defined(__x86_64__)
#error SoundDevicePcm requires an x64 consumer.
#endif

#include "PcmClient.h"
#include "PcmStatistics.h"

namespace dsdpcm::sdk {
using Client = sdclient::Client;
using PacketHandler = sdclient::Consumer;
using sdclient::exactNormal;
using sdpcm::Caps;
using sdpcm::Record;
using sdpcm::Status;
}
