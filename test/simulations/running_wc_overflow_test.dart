import 'package:flutter_test/flutter_test.dart';
import 'package:plumbing_and_heating/simulations/running_wc_sim.dart';

void main() {
  void run(InternalOverflowModel m, double seconds) {
    for (var i = 0; i < seconds * 10; i++) {
      m.tick(0.1);
    }
  }

  test('faulty fill valve overfills the cistern into the pan', () {
    final m = InternalOverflowModel();
    expect(m.spillingIntoPan, isFalse);
    run(m, 10);
    expect(m.level, InternalOverflowModel.overflowLevel);
    expect(m.spillingIntoPan, isTrue);
  });

  test('fill valve can only be opened once isolated and drained', () {
    final m = InternalOverflowModel();
    expect(m.canOpenValve, isFalse);
    m.supplyOn = false;
    expect(m.canOpenValve, isFalse);
    m.flush();
    run(m, 3);
    expect(m.drained, isTrue);
    expect(m.canOpenValve, isTrue);
  });

  test('renewing the diaphragm makes it shut off at the water line', () {
    final m = InternalOverflowModel();
    run(m, 10);
    m.supplyOn = false;
    m.flush();
    run(m, 3);
    m.capOff = true;
    m.diaphragmRenewed = true;
    m.capOff = false;
    m.supplyOn = true;
    run(m, 30);
    expect(m.level, InternalOverflowModel.waterLine);
    expect(m.spillingIntoPan, isFalse);
    expect(m.canCycleTest, isTrue);
    m.cycleTest();
    run(m, 30);
    expect(m.cycleTested, isTrue);
    expect(m.level, InternalOverflowModel.waterLine);
    expect(m.spillingIntoPan, isFalse);
  });

  test('restoring the supply without a repair overfills again', () {
    final m = InternalOverflowModel();
    m.supplyOn = false;
    m.flush();
    run(m, 3);
    m.supplyOn = true;
    run(m, 30);
    expect(m.spillingIntoPan, isTrue);
  });
}
