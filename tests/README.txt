This directory is for unit tests for the livery colorscheme framework.

* Want to run the test cases? do:
  $ make test
and the makefile will automatically fetch the mini.test dependency into 
the "deps/" folder.

* Want to create new test cases? 
  Create a new file named test_<whatever>.lua and place it inside this
  folder.
  Write the unit tests, and make sure to return the case set.
  More information about minitest at <github.com/mini-nvim/mini.test>.
The file will automatically be ran by mini.test after running make test.
