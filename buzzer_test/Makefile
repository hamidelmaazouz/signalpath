# ==========================================================================
# Parameter Configuration Variables
# ==========================================================================
PROJECT   = buzzer_test
IMAGE     = hamidelmaazouz/quartus-prime-lite:18.1
CIRCT_BIN = /opt/llvm/circt/bin

FPGA_PART = ep4ce6
CABLE     = usb-blaster

# ==========================================================================
# DEFAULT RULE
# ==========================================================================
all: sim compile

# ==========================================================================
# LOCAL SIMULATION FLOW
# ==========================================================================
sim:
	@echo "🖥️ Compiling Verilog testbench natively on Mac..."
	iverilog -o $(PROJECT)_sim.out $(PROJECT).v $(PROJECT)_tb.v
	@echo "🏃 Running simulation engine to generate waveform tracking data..."
	vvp $(PROJECT)_sim.out

view: sim
	@echo "📊 Launching Surfer..."
	surfer simulation.vcd &

view-gtk: sim
	@echo "📊 Launching GTKWave (Legacy Viewer)..."
	gtkwave simulation.vcd &

# ==========================================================================
# HARDWARE SYNTHESIS FLOW (Intel Quartus via Docker AMD64 Emulation)
# ==========================================================================
compile:
	@echo "🚀 Launching Quartus 18.1"
	docker run --rm --platform linux/amd64 \
		--env QENV_DISABLE_CPU_CHECK=1 \
		--env LC_ALL=C \
		-v /sys:/sys:ro \
		-v "$$(dirname $$(pwd))":/workspace \
		-w /workspace/$(PROJECT) \
		$(IMAGE) \
		quartus_sh --flow compile $(PROJECT)

	@echo "🔄 Converting SOF to RBF format..."
	docker run --rm --platform linux/amd64 \
		-v "$$(dirname $$(pwd))":/workspace \
		-w /workspace/$(PROJECT) \
		$(IMAGE) \
		quartus_cpf -c $(PROJECT).sof $(PROJECT).rbf

flash:
	@echo "🔌 Flashing the RZ-EasyFPGA board natively..."
	openfpgaloader -c $(CABLE) --fpga-part $(FPGA_PART) $(PROJECT).rbf

clean:
	@echo "🧹 Cleaning up simulation and project build logs..."
	rm -rf db incremental_db greybox_tmp *.qws *.sof *.pof *.rpt *.summary *.pin *.done *.jdi *.sld *.rbf *.smsg $(PROJECT)_sim.out simulation.vcd

# ==========================================================================
# CIRCT PIPELINE TARGETS
# ==========================================================================
Z3_DYLIB = /opt/homebrew/lib/libz3.dylib

circt-ir:
	@echo "📐 circt-verilog: Verilog → hw/comb/seq MLIR IR"
	$(CIRCT_BIN)/circt-verilog --ir-hw $(PROJECT).v | tee $(PROJECT).mlir

circt-ir-opt: circt-ir
	@echo "⚙️  circt-opt: canonicalize + CSE"
	$(CIRCT_BIN)/circt-opt --canonicalize --cse $(PROJECT).mlir

circt-emit-sv: circt-ir
	@echo "📤 circt-opt: lower seq → SV, export SystemVerilog"
	$(CIRCT_BIN)/circt-opt --lower-seq-to-sv --export-verilog $(PROJECT).mlir | tee $(PROJECT)_lowered.sv

circt-synth: circt-ir
	@echo "🔗 circt-synth: logic synthesis → AIG"
	$(CIRCT_BIN)/circt-synth $(PROJECT).mlir

circt-bmc:
	@echo "🔍 circt-bmc: bounded model checking (circt/05_bmc.mlir)"
	$(CIRCT_BIN)/circt-bmc -b 10 --run --module toggle_check \
		--shared-libs=$(Z3_DYLIB) circt/05_bmc.mlir

circt-lec:
	@echo "⚖️  circt-lec: logical equivalence check (circt/06_lec.mlir)"
	$(CIRCT_BIN)/circt-lec --c1=add_v1 --c2=add_v2 \
		--shared-libs=$(Z3_DYLIB) circt/06_lec.mlir

circt-sim: circt-ir
	@echo "🖥️  arcilator: emit LLVM IR for simulation model"
	$(CIRCT_BIN)/arcilator --emit-llvm --observe-ports --observe-registers \
		--state-file=$(PROJECT)_arc_state.json \
		$(PROJECT).mlir -o $(PROJECT)_arc.ll

circt-arc: circt-ir
	@echo "🔬 arcilator: show Arc dialect intermediate"
	$(CIRCT_BIN)/arcilator --emit-mlir --until-before=llvm-lowering $(PROJECT).mlir

circt-smt: circt/09_smt.mlir
	@echo "🧮 circt-opt: lower combinational hw → SMT bitvector dialect"
	$(CIRCT_BIN)/circt-opt --convert-hw-to-smt --convert-comb-to-smt $<

circt-sim-bin: circt-sim
	@echo "🔨 clang: compile arcilator LLVM IR + C driver → native binary"
	clang $(PROJECT)_arc.ll circt/sim_driver.c -o $(PROJECT)_sim
	@echo "▶️  running simulation (3 buzzer periods)..."
	./$(PROJECT)_sim $(PROJECT)_sim.vcd

circt-lit:
	@echo "🧪 lit: run all CIRCT IR demo tests in circt/"
	lit circt/

circt-all: circt-ir circt-ir-opt circt-emit-sv circt-synth circt-bmc circt-lec \
           circt-arc circt-smt circt-sim circt-sim-bin circt-lit
	@echo "✅ Full CIRCT pipeline complete"

circt-clean:
	@echo "🧹 Cleaning CIRCT intermediates..."
	rm -f $(PROJECT).mlir $(PROJECT)_lowered.sv \
	      $(PROJECT)_arc.ll $(PROJECT)_arc_state.json \
	      $(PROJECT)_sim $(PROJECT)_sim.vcd
