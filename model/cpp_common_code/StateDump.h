//StateDump.h
//Original Author: Neha Karanjkar
//Model Author: Claude Opus 5.6
//
//Writes the final state of a run to a text file, for the simulators'
//--dump-state option. validation/compare_models.py compares these files
//between two models, or between two builds of one. One item per line:
//
//    CYCLES <decimal>
//    CORE <i> <halted 0 or 1> <instructions fetched, decimal>
//    REG core<i>.<name> <hex_value>
//    MEM <hex_addr> <hex_value>
//
//REG covers every register a program can change: psr, wim, tbr, y, pc,
//npc, fsr, g1-g7, f0-f31, asr1-asr31, and all the windowed registers,
//not just the current window's, as r[0] .. r[16*NWINDOWS-1]. Zero
//registers are written too, but a memory word is written only if it is
//not zero.

#ifndef STATE_DUMP_H
#define STATE_DUMP_H

#include "MemCore.h"
#include "SparcCore.h"
#include <cstdio>
#include <iostream>
#include <string>
#include <vector>

class StateDump
{
	public:
		//Does nothing if no file was asked for.
		explicit StateDump(const std::string& fileName) : name_(fileName), file_(NULL)
		{
			if (!name_.empty())
				file_ = std::fopen(name_.c_str(), "w");
		}
		StateDump(const StateDump&) = delete;
		StateDump& operator=(const StateDump&) = delete;

		void cycles(unsigned long n)
		{
			if (file_)
				std::fprintf(file_, "CYCLES %lu\n", n);
		}

		void core(unsigned int i, SparcCore& core, bool halted)
		{
			if (!file_)
				return;
			Registers& reg = core.reg;
			std::fprintf(file_, "CORE %u %d %u\n", i, halted ? 1 : 0, core.stats.ifetches);
			word(i, "psr", reg.PSR);
			word(i, "wim", reg.WIM);
			word(i, "tbr", reg.TBR);
			word(i, "y",   reg.Y);
			word(i, "pc",  reg.PC);
			word(i, "npc", reg.nPC);
			word(i, "fsr", reg.FSR);
			for (int n = 1; n < 8; n++)
				word(i, "g" + std::to_string(n), reg.G[n]);
			for (int n = 0; n < 32; n++)
				word(i, "f" + std::to_string(n), reg.f[n]);
			for (int n = 1; n < 32; n++)
				word(i, "asr" + std::to_string(n), reg.ASR[n]);
			for (int n = 0; n < 16 * NWINDOWS; n++)
				word(i, "r[" + std::to_string(n) + "]", reg.R[n]);
		}

		//Every cache is write-through, so main memory is up to date.
		void memory(const MemCore& mem)
		{
			if (!file_)
				return;
			for (unsigned int n = 0; n < MemCore::nwords; n++)
				if (mem.core[n] != 0)
					std::fprintf(file_, "MEM 0x%x 0x%x\n", n << 2, mem.core[n]);
		}

		//False if the file could not be written.
		bool close()
		{
			if (name_.empty())
				return true;
			bool ok = file_ && !std::ferror(file_);
			if (file_)
				ok = (std::fclose(file_) == 0) && ok;
			file_ = NULL;
			if (!ok)
				std::cerr << "ERROR: could not write " << name_ << "\n";
			return ok;
		}

	private:
		std::string name_;
		std::FILE*  file_;

		void word(unsigned int i, const std::string& name, uint32_t value)
		{
			std::fprintf(file_, "REG core%u.%s 0x%x\n", i, name.c_str(), value);
		}
};

#endif
