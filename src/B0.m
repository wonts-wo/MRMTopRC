function B = B0()
% B0  Strain-displacement matrix for a unit-square bilinear Q4 element.
%
% Syntax:
%   B = B0()
%
% Output:
%   B - (3x8) strain-displacement matrix at element center (xi=0, eta=0)
%       Row 1: eps_xx   (normal strain, x-direction)
%       Row 2: eps_yy   (normal strain, y-direction)
%       Row 3: gamma_xy (engineering shear strain)
%       Column DOF order: [u1 v1 u2 v2 u3 v3 u4 v4]
%
% Note:
%   Derived analytically for a unit square element.
%   Element strain is computed as:  epsilon = B * Ue
%
% =========================================================================
% SPDX-License-Identifier: GPL-3.0-or-later
% Copyright (C) 2026 Jaehee Choi, Donghyuk Jung, Korea University
% Laboratory : Smart Structure Research Laboratory
% Contact    : wogmlmm@korea.ac.kr
%
% This program is free software: you can redistribute it and/or modify
% it under the terms of the GNU General Public License as published by
% the Free Software Foundation, either version 3 of the License, or
% (at your option) any later version.
%
% This program is distributed in the hope that it will be useful,
% but WITHOUT ANY WARRANTY; without even the implied warranty of
% MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
% GNU General Public License for more details.
%
% You should have received a copy of the GNU General Public License
% along with this program.  If not, see <https://www.gnu.org/licenses/>.
% =========================================================================

B = 0.5 * [-1  0  1  0  1  0 -1  0;
             0 -1  0 -1  0  1  0  1;
            -1 -1 -1  1  1  1  1 -1];
end
