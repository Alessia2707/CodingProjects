# Code to pull driver laps from Fast F1 API
import numpy as np
from matplotlib import pyplot as plt
import fastf1
import fastf1.plotting

session = fastf1.get_session(2026, 'Azerbaijan', 'Q')
session.load(telemetry=True, laps=True)
RUS_lap = session.laps.pick_driver('RUS').pick_fastest()
RUS_dist = RUS_lap.get_car_data().add_distance()
LEC_lap = session.laps.pick_driver('LEC').pick_fastest()
LEC_dist = LEC_lap.get_car_data().add_distance()

# Get the correct drvier colours
fastf1.plotting.setup_mpl(mpl_timedelta_support=True,color_scheme='fastf1')
mer_color = fastf1.plotting.get_team_color(RUS_lap['Team'], session=session)
fer_color = fastf1.plotting.get_team_color(LEC_lap['Team'], session=session)

fig, ax = plt.subplots()
ax.plot(RUS_dist['Distance'], RUS_dist['Speed'], color=mer_color, label='RUS')
ax.plot(LEC_dist['Distance'], LEC_dist['Speed'], color=fer_color, label='LEC')

ax.set_xlabel('Distance in m')
ax.set_ylabel('Speed in km/h')

ax.legend()
plt.suptitle(f"Fastest Lap Comparison \n "
             f"{session.event['EventName']} {session.event.year} Qualifying")

plt.show()
