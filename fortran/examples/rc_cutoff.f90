program rc_cutoff
  use, intrinsic :: iso_c_binding
  use ricemath_circuits
  implicit none
  real(c_double) :: fc
  integer(c_int32_t) :: status

  fc = 0.0_c_double
  call circuits_rc_cutoff_hz(10000.0_c_double, 1.0e-8_c_double, fc, status)
  print "(a, i0, a, f10.4)", "status ", status, ", cutoff Hz ", fc
  call circuits_rc_cutoff_hz(-1.0_c_double, 1.0e-8_c_double, fc, status)
  print "(a, i0, a, f10.4)", "status ", status, ", cutoff Hz ", fc
end program rc_cutoff
