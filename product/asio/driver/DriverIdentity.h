#pragma once
#include <windows.h>
#include <unknwn.h>
#include <objbase.h>
#include <iasiodrv.h>
// Product-owned identity, A02 test candidate. No changes to WASAPI identity.
inline constexpr GUID SDClsid={0x81482bb3,0x3a83,0x46df,{0x92,0xe9,0x39,0xd0,0x52,0x6a,0x6f,0xa1}};
inline constexpr wchar_t SDClsidText[]=L"{81482BB3-3A83-46DF-92E9-39D0526A6FA1}";
inline constexpr char SDName[]="DSDPCM (Sound-Device)";
