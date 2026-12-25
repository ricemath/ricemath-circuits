! Tests of the Fortran binding: replay of the fixtures of tests/data, errors, and a few C results.
! Run from the folder fortran/ (the gate does this): fpm test
program replay
  use, intrinsic :: iso_c_binding
  use ricemath_circuits
  use fixture_calls
  implicit none
  integer :: replayed, failures

  replayed = 0
  failures = 0
  call replay_files(replayed, failures)
  call check_errors(failures)
  call check_c_results(failures)
  if (replayed < 100) then
    print *, "FAIL: only", replayed, "fixture rows replayed"
    failures = failures + 1
  end if
  print *, "fixture rows replayed:", replayed
  if (failures /= 0) then
    print *, "FAILURES:", failures
    error stop 1
  end if
  print *, "ok"

contains

  subroutine replay_files(replayed, failures)
    integer, intent(inout) :: replayed, failures
    character(len=*), parameter :: files(3) = [character(len=24) :: "networks.tsv", "reactance.tsv", "led_timer.tsv"]
    character(len=2048) :: line
    character(len=64) :: name
    integer :: f, unit, ios, t1, t2, t3, n
    real(c_double) :: x(8), want, got
    integer(c_int32_t) :: status
    logical :: found

    do f = 1, size(files)
      open(newunit=unit, file="../tests/data/" // trim(files(f)), status="old", action="read", iostat=ios)
      if (ios /= 0) then
        print *, "FAIL: cannot open fixture", trim(files(f))
        failures = failures + 1
        cycle
      end if
      do
        read(unit, "(a)", iostat=ios) line
        if (ios /= 0) exit
        if (line(1:3) /= "fn" // achar(9)) cycle
        t1 = index(line(4:), achar(9)) + 3
        name = line(4:t1 - 1)
        t2 = index(line(t1 + 1:), achar(9)) + t1
        t3 = index(line(t2 + 1:), achar(9)) + t2
        if (t3 == t2) t3 = len_trim(line) + 1
        n = count_numbers(line(t1 + 1:t2 - 1))
        if (n < 1 .or. n > 8) cycle
        read(line(t1 + 1:t2 - 1), *) x(1:n)
        if (count_numbers(line(t2 + 1:t3 - 1)) /= 1) cycle
        read(line(t2 + 1:t3 - 1), *) want
        got = -huge(1.0_c_double)
        call call_plain(trim(name), x, n, got, status, found)
        if (.not. found) cycle
        replayed = replayed + 1
        if (status /= 0) then
          print *, "FAIL status", trim(name), status
          failures = failures + 1
        else if (abs(got - want) > 1.0e-12_c_double * max(abs(want), 1.0e-300_c_double)) then
          print *, "FAIL value", trim(name), got, want
          failures = failures + 1
        end if
      end do
      close(unit)
    end do
  end subroutine

  integer function count_numbers(text) result(k)
    character(len=*), intent(in) :: text
    integer :: i
    logical :: inside
    k = 0
    inside = .false.
    do i = 1, len(text)
      if (text(i:i) == " ") then
        inside = .false.
      else if (.not. inside) then
        inside = .true.
        k = k + 1
      end if
    end do
  end function

  subroutine check_errors(failures)
    integer, intent(inout) :: failures
    real(c_double) :: out
    integer(c_int32_t) :: status
    type(circuits_detail_t), target :: detail
    out = 42.0_c_double
    call circuits_rc_time_constant(-1.0_c_double, 1.0e-6_c_double, out, status)
    call expect(status == CIRCUITS_INVALID .and. out == 42.0_c_double, "negative resistance is rejected", failures)
    call circuits_rc_time_constant(ieee_nan(), 1.0e-6_c_double, out, status)
    call expect(status == CIRCUITS_INVALID .and. out == 42.0_c_double, "NaN is rejected", failures)
    ! the detail of the C library, and a null pointer for a group
    status = rm_circuits_rc_time_constant(-1.0_c_double, 1.0e-6_c_double, out, c_loc(detail))
    call expect(status == CIRCUITS_INVALID .and. detail%kind == CIRCUITS_INVALID .and. detail%reason(1) /= c_null_char, &
                "the detail holds kind and reason", failures)
    status = rm_circuits_series([1.0_c_double], 0_c_size_t, out, c_null_ptr)
    call expect(status == CIRCUITS_LENGTH .or. status == CIRCUITS_INVALID, "empty group is rejected", failures)
    ! after the errors the library still works
    call circuits_rc_time_constant(1000.0_c_double, 1.0e-6_c_double, out, status)
    call expect(status == 0 .and. abs(out - 1.0e-3_c_double) < 1.0e-15_c_double, "call after an error", failures)
  end subroutine

  subroutine check_c_results(failures)
    integer, intent(inout) :: failures
    real(c_double) :: out, group(2)
    integer(c_int32_t) :: status
    group = [100.0_c_double, 100.0_c_double]
    status = rm_circuits_parallel(group, 2_c_size_t, out, c_null_ptr)
    call expect(status == 0 .and. abs(out - 50.0_c_double) < 1.0e-12_c_double, "parallel of two 100 ohm", failures)
    status = rm_circuits_series(group, 2_c_size_t, out, c_null_ptr)
    call expect(status == 0 .and. abs(out - 200.0_c_double) < 1.0e-12_c_double, "series of two 100 ohm", failures)
    status = rm_circuits_nearest_e_series(4800.0_c_double, 2_c_int32_t, out, c_null_ptr)
    call expect(status == 0 .and. abs(out - 4700.0_c_double) < 1.0e-9_c_double, "nearest E12 of 4800", failures)
    status = rm_circuits_nearest_e_series(4800.0_c_double, 9_c_int32_t, out, c_null_ptr)
    call expect(status == CIRCUITS_INVALID, "unknown series is rejected", failures)
  end subroutine

  real(c_double) function ieee_nan() result(r)
    use, intrinsic :: ieee_arithmetic
    r = ieee_value(r, ieee_quiet_nan)
  end function

  subroutine expect(ok, what, failures)
    logical, intent(in) :: ok
    character(len=*), intent(in) :: what
    integer, intent(inout) :: failures
    if (.not. ok) then
      print *, "FAIL:", what
      failures = failures + 1
    end if
  end subroutine

end program replay
