#define COBJMACROS
#include <windows.h>
#include <dxgi.h>
#include <stdio.h>
int main(void){
 IDXGIFactory1 *f=NULL; IDXGIAdapter1 *a=NULL;DXGI_ADAPTER_DESC1 d={0};
 HRESULT hr=CreateDXGIFactory1(&IID_IDXGIFactory1,(void**)&f);
 if(FAILED(hr)){printf("factory error %lx\n",hr);return 1;}
 hr=IDXGIFactory1_EnumAdapters1(f,0,&a);
 if(FAILED(hr)){printf("adapter error %lx\n",hr);return 2;}
 hr=IDXGIAdapter1_GetDesc1(a,&d);
 printf("GPU hr=%lx name=%ls vendor=%04x device=%04x\n",hr,d.Description,d.VendorId,d.DeviceId);
 IDXGIAdapter1_Release(a);IDXGIFactory1_Release(f);return FAILED(hr);
}
