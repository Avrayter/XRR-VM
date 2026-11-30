module arch.executer.exe64;
import arch.executer.formats;
import arch.objects.systembus;
import arch.objects.insoutcome;
import arch.objects.core;

const Format[ubyte] formatPerOpcode =
[
    0x02: Format.FMT_J, 
    0x03: Format.FMT_W,
    0x04: Format.FMT_W, 
    0x05: Format.FMT_W, 
    0x06: Format.FMT_W, 
    0x07: Format.FMT_S, 
    0x08: Format.FMT_O, 
    0x09: Format.FMT_W,
    0x0a: Format.FMT_W,
    0x0b: Format.FMT_W,
    0x0b: Format.FMT_W,
    0x0c: Format.FMT_W,
    0x0d: Format.FMT_W,
];

InstructionOutcome executeInstruction(ref SystemBus systemBus, ref Cpu cpu, ushort cpuCoreId, uint instruction)
{
    ubyte opcode = cast(ubyte) instruction;
    const Format* fptr = opcode in formatPerOpcode;
    if(fptr is null) return InstructionOutcome(2);
    assert(0); //TODO: finish
}

InstructionOutcome iJmp(ref Cpu cpu, ushort cpuCoreID, ushort immX){
    if(cpuCoreID >= cpu.cores.length) return InstructionOutcome(3);
    cpu.cores.ptr[cpuCoreID].pc += 2 * ( cast (int) cast (short) immX);
    return InstructionOutcome(0);
}

InstructionOutcome iJrnzJrz(ref Cpu cpu, ushort cpuCoreId, DecodedFormatW dw){
    if(cpuCoreId >= cpu.cores.length) return InstructionOutcome(3);
    cpu.cores.ptr[cpuCoreId].pc = cpu.cores.ptr[cpuCoreId].pc + 
    ((dw.regY == 0) == (dw.specZ == 0))? 0 : 2 * cast(int) cast(short) dw.immX;
    return InstructionOutcome(0);
}

InstructionOutcome iWtbWtbc(ref Cpu cpu, ushort cpuCoreId, DecodedFormatW dw){
    if(cpuCoreId >= cpu.cores.length) return InstructionOutcome(3);
    size_t ryVal = cpu.cores.ptr[cpuCoreId].getregval(dw.regY);
    if((dw.specZ << 2) == 0)
    {
        ryVal = 0;
    }
    dw.specZ &= 0x3;
    ushort* loc = cast (ushort*) &ryVal;
    loc += 2* dw.specZ;
    *loc = dw.immX;
    cpu.cores.ptr[cpuCoreId].writeregval(dw.regY, ryVal);
    return InstructionOutcome(0);
}

InstructionOutcome i0x06(ref Cpu cpu, ushort cpuCoreId, DecodedFormatW dw){
    if(cpuCoreId >= cpu.cores.length) return InstructionOutcome(3);
    size_t ryVal = cpu.cores.ptr[cpuCoreId].getregval(dw.regY);
    switch(dw.specZ){
        case 0:
            ryVal += dw.immX;
            break;
        case 1:
            ryVal -= dw.immX;
            break;
        case 2:
            ryVal >>= cast (short) dw.immX;
            break;
        case 3:
            ryVal >>>= cast (short) dw.immX;
            break;
        case 4: 
            ryVal &= cast(size_t) dw.immX;
            break;
        case 5: 
            ryVal |= cast(size_t) dw.immX;
            break;
        case 6: 
            ryVal ^= cast(size_t) dw.immX;
            break;
        case 7: 
            ryVal *= cast(short) dw.immX;
            break;
        default:
            assert(0);
    }
    cpu.cores.ptr[cpuCoreId].writeregval(dw.regY, ryVal);
    return InstructionOutcome(0);
}

InstructionOutcome i0x08(Cpu cpu, ushort cpuCoreId, DecodedFormatO decO){
    if(cpuCoreId >= cpu.cores.length) return InstructionOutcome(3);
    size_t ryVal = cpu.cores.ptr[cpuCoreId].getregval(decO.regY);
    size_t rxVal = cpu.cores.ptr[cpuCoreId].getregval(decO.regX);
    size_t rzVal = cpu.cores.ptr[cpuCoreId].getregval(decO.regZ);
    switch (decO.specV){
        case 0:
        switch(decO.specW){
        case 0:
            ryVal = rxVal + rzVal;
            break;
        case 1:
            ryVal = rzVal - rxVal;
            break;
        case 2:
            ryVal = rzVal >>> rxVal;
            break;
        case 3:
            ryVal = rzVal >> cast(ptrdiff_t) rxVal;
            break;
        case 4:
            ryVal = rzVal & rxVal;
            break;
        case 5:
            ryVal = rzVal | rxVal;
            break;
        case 6:
            ryVal = rzVal ^ rxVal;
            break;
        case 7:
            ryVal = cast(size_t) (cast(ptrdiff_t) rzVal * cast(ptrdiff_t) rxVal);
            break;
        case 8:
            ryVal = rzVal * rxVal;
            break;
        case 9:
            return InstructionOutcome(255); //not done
            break;
        case 10:
            return InstructionOutcome(255); //not done
            break;
        case 11:
            ryVal = cast(size_t) (rzVal == rxVal);
            break;
        case 12:
            ryVal = cast(size_t) (rzVal > rxVal);
            break;
        case 13:
            ryVal = cast(size_t) (cast(ptrdiff_t) rzVal > cast(ptrdiff_t) rxVal);
            break;
        case 14:
            ryVal = cast(size_t) (rzVal <= rxVal);
            break;
        case 15:
            ryVal = cast(size_t) (cast(ptrdiff_t) rzVal <= cast(ptrdiff_t) rxVal);
            break;
        default:
            assert(0);
        } break;break;
        case 1:
        switch(decO.specW){
            case 0:
            cpu.cores.ptr[cpuCoreId].pc = (rxVal == rzVal) ? ryVal : cpu.cores.ptr[cpuCoreId].pc;
            break;
            default:
            return InstructionOutcome(4);
        }
        break;
        default:
            return InstructionOutcome(4); //meaning nonexistant
    }
    //TODO: finish
    return InstructionOutcome(0);
}
