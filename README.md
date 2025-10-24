# Educational Space Planning

Facility design contract for educational institutions planning new spaces or renovations. Tracks enrollment projections, manages classroom allocations with space constraints, coordinates furniture selections, and maintains comprehensive project records.

## Design Workflow

Planners create projects with total available square footage. Enrollment forecasts help determine space requirements based on projected student counts and growth rates. Classroom allocations specify room types, capacities, and square footage - the contract validates that total allocated space never exceeds available space. Furniture selections track quantities and costs for budget planning.

## Space Optimization

The allocate-classroom function calculates running totals of allocated space and enforces the constraint check before accepting new allocations. This prevents over-allocation and helps planners optimize space utilization. Projects progress from "planning" status to "finalized" once the design is complete.
