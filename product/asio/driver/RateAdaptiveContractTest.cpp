#ifdef NDEBUG
#undef NDEBUG
#endif
#include "AsioSupply.h"
#include <cassert>
#include <cstdio>
#include <memory>
using namespace sd;
int main() {
    constexpr unsigned rates[]{44100,48000,88200,96000,176400,192000,352800,384000,705600,768000};
    constexpr unsigned matrix[][4]{{29,59,118,235},{32,64,128,256},{59,118,235,470},{64,128,256,512},{118,235,470,941},{128,256,512,1024},{235,470,941,1882},{256,512,1024,2048},{470,941,1882,3763},{512,1024,2048,4096}};
    auto core=std::make_unique<asio_capture::Core>();
    auto supply=std::make_unique<asio_supply::DirectSupply>();
    std::uint64_t epoch=0, total=0;
    unsigned cases=0;
    const auto unused=[](const asio_supply::Record&){return true;};
    for(unsigned i=0;i<std::size(rates);++i) {
        const auto rate=rates[i], minimum=matrix[i][0];
        assert(asio_capture::minimumHostFrames(rate)==minimum);
        assert(!core->start(epoch+1,rate,minimum-1));
        assert(!supply->start(epoch+1,rate,minimum-1,10000000));
        assert(!core->start(epoch+1,rate,4097));
        assert(!supply->start(epoch+1,rate,4097,10000000));
        asio_supply::Record bad{};
        bad.rate=rate;bad.epoch=epoch+1;bad.frequency=10000000;bad.frames=bad.hostFrames=minimum-1;bad.spanCount=1;
        bad.spans[0]={0,1,0,minimum-1,minimum-1,0};
        assert(!asio_supply::validShape(bad));
        for(unsigned h: {minimum,matrix[i][1],matrix[i][2],matrix[i][3],minimum+1,4096u}) {
            ++epoch;
            assert(core->start(epoch,rate,h));
            assert(supply->start(epoch,rate,h,10000000));
            assert(!core->start(epoch+1,rate,h));
            assert(!supply->start(epoch+1,rate,h,10000000));
            asio_supply::Validator validator;
            std::array<std::byte,4096*4> l{},r{};
            for(unsigned generation=0;generation<3;++generation) {
                for(unsigned j=0;j<h*4;++j) {l[j]=std::byte((j+generation*71)%256);r[j]=std::byte((j*3+generation*17)%256);}
                asio_capture::Ticket ticket{};
                assert(core->begin(generation%2,ticket));
                const auto proof=generation==2?asio_capture::Proof::terminalRelease:asio_capture::Proof::explicitCompletion;
                assert(core->complete(ticket,proof,generation+1,{l.data(),h*4},{r.data(),h*4}));
                asio_capture::Block b{};
                assert(core->pop(b));
                assert(supply->push(b,[&](const asio_supply::Record& record){
                    assert(record.frames==h&&record.hostFrames==h&&record.spanCount==1&&record.rate==rate&&record.epoch==epoch&&record.seq==generation);
                    for(unsigned j=0;j<h;++j) {assert(std::memcmp(record.pcm.data()+j*8,l.data()+j*4,4)==0);assert(std::memcmp(record.pcm.data()+j*8+4,r.data()+j*4,4)==0);}
                    return validator.accept(record);
                }));
                total+=h;
            }
            assert(core->finish());
            assert(supply->finish(true,unused));
            assert(validator.finish(3ull*h,3));
            assert(!core->start(epoch,rate,h));
            assert(!supply->start(epoch,rate,h,10000000));
            ++cases;
        }
    }
    assert(!core->start(epoch+1,12345,32));
    assert(!supply->start(epoch+1,12345,32,10000000));
    std::printf("PASS: %u synthetic cases, %llu exact frames across %zu rates\n",
                cases,static_cast<unsigned long long>(total),std::size(rates));
}
