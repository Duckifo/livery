# <center>Livery</center>


![image](.media/1665_Girl_with_a_Pearl_Earring_cropped.jpg)
---

Livery is an opinionated Neovim colorscheme development framework that constructs Neovim's minimal highlight API into a structured, dynamic build process. 

There countless ways of writing a colorscheme. What neovim's base highlight API provides is an open canvas, available for any colorscheme developer personal preferences. By rule it is minimal, while that is great for extensive work a colorscheme often consists of the same components. While livery is not as extensive as the bare API, it is so by design.

### Not Just a Wrapper

What feeds into the design philosophy is that livery does not need to keep it minimal. As stated a minimal interface is great for extensibility, but it lacks convention. In it's core livery operates on mutations, merges and compiles. This brings lots of possibilities, but the biggest might be the possibility to trace a change all the way back to where it was declared. This solution also enables livery to enforce it's framework guides, by being able to evaluate errors in the usage of the framework. This brings internal complexity in favour for the interface.

### Features


