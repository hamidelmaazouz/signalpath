import lit.formats
import os

config.name = "buzzer_test CIRCT"
config.test_format = lit.formats.ShTest(True)
config.suffixes = [".mlir"]

CIRCT_BIN  = os.environ.get("CIRCT_BIN",  "/opt/llvm/circt/bin")
LLVM_BIN   = os.environ.get("LLVM_BIN",   "/opt/llvm/llvm-22/bin")
Z3_DYLIB   = os.environ.get("Z3_DYLIB",   "/opt/homebrew/lib/libz3.dylib")

config.environment["PATH"] = LLVM_BIN + os.pathsep + CIRCT_BIN + os.pathsep + os.environ.get("PATH", "")

config.substitutions = [
    ("%circt-verilog", os.path.join(CIRCT_BIN, "circt-verilog")),
    ("%circt-opt",     os.path.join(CIRCT_BIN, "circt-opt")),
    ("%circt-synth",   os.path.join(CIRCT_BIN, "circt-synth")),
    ("%circt-bmc",     os.path.join(CIRCT_BIN, "circt-bmc")),
    ("%circt-lec",     os.path.join(CIRCT_BIN, "circt-lec")),
    ("%arcilator",     os.path.join(CIRCT_BIN, "arcilator")),
    ("%firtool",       os.path.join(CIRCT_BIN, "firtool")),
    ("%FileCheck",     os.path.join(LLVM_BIN,  "FileCheck")),
    ("%z3-dylib",      Z3_DYLIB),
]
